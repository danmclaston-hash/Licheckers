-- Friends, games planned between friends, notifications, and the leaderboard.
-- The app never writes these tables itself: every change goes through one
-- function that checks who may do it.

-- ---------------------------------------------------------------------
-- Friends
-- ---------------------------------------------------------------------
-- One row per pair (the smaller id first), so two people can never have two
-- different friendships.
create table public.friend_links (
  a uuid not null references auth.users (id) on delete cascade,
  b uuid not null references auth.users (id) on delete cascade,
  asked_by uuid not null,
  friends boolean not null default false,   -- false: still a request
  created_at timestamptz not null default now(),
  primary key (a, b),
  check (a < b),
  check (asked_by in (a, b))
);
create index friend_links_b on public.friend_links (b);
create table public.blocks (
  by_user uuid not null references auth.users (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (by_user, user_id),
  check (by_user <> user_id)
);
create index blocks_user on public.blocks (user_id);

-- ---------------------------------------------------------------------
-- Games planned between two friends (now, or at a time)
-- ---------------------------------------------------------------------
create table public.matches (
  id uuid primary key default gen_random_uuid(),
  from_user uuid not null references auth.users (id) on delete cascade,
  to_user uuid not null references auth.users (id) on delete cascade,
  variant text not null check (variant ~ '^[a-z]{3,20}$'),
  base_min int not null check (base_min between 0 and 180),
  inc_sec int not null check (inc_sec between 0 and 180),
  rated boolean not null default true,
  at_once boolean not null,
  starts_at timestamptz not null,
  status text not null default 'asked'
    check (status in ('asked', 'accepted', 'refused', 'cancelled', 'played')),
  game_id text,
  created_at timestamptz not null default now(),
  check (from_user <> to_user),
  check (base_min + inc_sec > 0)
);
create index matches_from on public.matches (from_user, starts_at);
create index matches_to on public.matches (to_user, starts_at);

-- ---------------------------------------------------------------------
-- Notifications: a row is written together with the thing it is about, and
-- the "notify" function sends it when its time has come.
-- ---------------------------------------------------------------------
create table public.notices (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  kind text not null check (kind in ('friend_asked', 'friend_accepted',
    'match_asked', 'match_accepted', 'match_cancelled', 'match_soon', 'match_now',
    'sponsor_waiting', 'sponsor_approved', 'sponsor_refused')),
  data jsonb not null default '{}',
  match_id uuid references public.matches (id) on delete cascade,
  send_at timestamptz not null default now(),
  sent_at timestamptz
);
create index notices_due on public.notices (send_at) where sent_at is null;
create index notices_user on public.notices (user_id);
create index notices_match on public.notices (match_id);

-- The browsers and phones that said yes to notifications. The address must
-- belong to a real push service: our server calls it, so it must never be
-- an address somebody made up.
create table public.push_devices (
  endpoint text primary key check (length(endpoint) <= 1000 and endpoint ~
    '^https://(fcm\.googleapis\.com|updates\.push\.services\.mozilla\.com|[a-z0-9.-]+\.notify\.windows\.com|web\.push\.apple\.com)/'),
  user_id uuid not null references auth.users (id) on delete cascade,
  p256dh text not null check (p256dh ~ '^[A-Za-z0-9_-]{80,100}$'),
  auth text not null check (auth ~ '^[A-Za-z0-9_-]{16,40}$'),
  lang text not null default 'en' check (lang ~ '^[a-z]{2}$'),
  created_at timestamptz not null default now()
);
create index push_devices_user on public.push_devices (user_id);
-- The key pair that proves a message comes from Licheckers. The notify
-- function makes it by itself the first time; nobody else can read it.
create table public.push_keys (
  one boolean primary key default true check (one),
  public_key text not null,
  private_jwk jsonb not null
);

do $$ declare t text; begin
  foreach t in array array['friend_links', 'blocks', 'matches', 'notices', 'push_devices', 'push_keys'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('revoke all on public.%I from anon, authenticated', t);
    execute format('grant all on public.%I to service_role', t);
  end loop;
end $$;

-- Wake the notify function up at once when something must be sent now.
create function public._wake_notify() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if to_regprocedure('net.http_post(text,jsonb,jsonb,jsonb,integer)') is not null
     and exists (select 1 from fresh where send_at <= now()) then
    perform net.http_post('https://pwasdcosnotwpaecyihl.supabase.co/functions/v1/notify/send');
  end if;
  return null;
end $$;
create trigger notices_wake after insert on public.notices
  referencing new table as fresh for each statement execute function public._wake_notify();

-- The notify function takes what is due, once. What could not be sent for an
-- hour is too old to be useful.
create function public.claim_notices() returns jsonb
language plpgsql security definer set search_path = public as $$
declare out jsonb;
begin
  delete from public.notices where sent_at < now() - interval '7 days';
  with due as (
    select id from public.notices
     where sent_at is null and send_at <= now()
     order by send_at limit 100 for update skip locked
  ), taken as (
    update public.notices n set sent_at = now() from due where n.id = due.id
    returning n.*
  )
  select coalesce(jsonb_agg(jsonb_build_object(
      'kind', t.kind, 'data', t.data, 'endpoint', d.endpoint,
      'p256dh', d.p256dh, 'auth', d.auth, 'lang', d.lang)), '[]') into out
    from taken t join public.push_devices d on d.user_id = t.user_id
   where t.send_at > now() - interval '1 hour';
  return out;
end $$;

create function public.save_push_device(p_endpoint text, p_p256dh text, p_auth text, p_lang text)
returns void language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid();
begin
  if me is null then raise exception 'sign in first'; end if;
  insert into public.push_devices (endpoint, user_id, p256dh, auth, lang)
  values (p_endpoint, me, p_p256dh, p_auth, p_lang)
  on conflict (endpoint) do update set user_id = me, p256dh = excluded.p256dh,
    auth = excluded.auth, lang = excluded.lang, created_at = now();
  -- The ten newest devices are enough for anybody.
  delete from public.push_devices where endpoint in (
    select endpoint from public.push_devices where user_id = me
     order by created_at desc offset 10);
end $$;
create function public.forget_push_device(p_endpoint text) returns void
language sql security definer set search_path = public as $$
  delete from public.push_devices where endpoint = p_endpoint and user_id = auth.uid()
$$;

create function public._name_of(p_user uuid) returns text
language sql stable security definer set search_path = public as $$
  select username::text from public.profiles where id = p_user
$$;
create function public._notice(p_user uuid, p_kind text, p_data jsonb,
  p_match uuid default null, p_at timestamptz default now()) returns void
language sql security definer set search_path = public as $$
  insert into public.notices (user_id, kind, data, match_id, send_at)
  values (p_user, p_kind, p_data, p_match, p_at)
$$;

-- ---------------------------------------------------------------------
-- Friends: ask, answer, remove, block
-- ---------------------------------------------------------------------
create function public.are_friends(x uuid, y uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.friend_links
                  where a = least(x, y) and b = greatest(x, y) and friends)
$$;

create function public.friend_ask(p_user uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  link public.friend_links;
begin
  if me is null then raise exception 'sign in first'; end if;
  if p_user = me or not exists (select 1 from public.profiles where id = p_user and name_chosen) then
    raise exception 'no such player';
  end if;
  if exists (select 1 from public.blocks where by_user = me and user_id = p_user) then
    raise exception 'you blocked this player';
  end if;
  -- Blocked by them: say nothing about it, and send nothing.
  if exists (select 1 from public.blocks where by_user = p_user and user_id = me) then return; end if;
  select * into link from public.friend_links
   where a = least(me, p_user) and b = greatest(me, p_user) for update;
  if found then
    if not link.friends and link.asked_by = p_user then perform public.friend_answer(p_user, true); end if;
    return; -- asked before, or friends already
  end if;
  if (select count(*) from public.friend_links where asked_by = me and not friends) >= 30 then
    raise exception 'too many open requests';
  end if;
  insert into public.friend_links (a, b, asked_by)
  values (least(me, p_user), greatest(me, p_user), me) on conflict do nothing;
  if found then
    perform public._notice(p_user, 'friend_asked', jsonb_build_object('name', public._name_of(me)));
  end if;
end $$;

create function public.friend_answer(p_user uuid, p_yes boolean) returns void
language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid();
begin
  if p_yes then
    update public.friend_links set friends = true
     where a = least(me, p_user) and b = greatest(me, p_user) and asked_by = p_user and not friends;
    if found then
      perform public._notice(p_user, 'friend_accepted', jsonb_build_object('name', public._name_of(me)));
    end if;
  else
    delete from public.friend_links
     where a = least(me, p_user) and b = greatest(me, p_user) and asked_by = p_user and not friends;
  end if;
end $$;

-- Planned games end when the friendship ends.
create function public._end_link(x uuid, y uuid) returns void
language sql security definer set search_path = public as $$
  delete from public.friend_links where a = least(x, y) and b = greatest(x, y);
  update public.matches set status = 'cancelled'
   where status in ('asked', 'accepted') and (from_user, to_user) in ((x, y), (y, x));
  delete from public.notices where sent_at is null and match_id in (
    select id from public.matches where status = 'cancelled' and (from_user, to_user) in ((x, y), (y, x)));
$$;

-- Take back a request, or stop being friends.
create function public.friend_remove(p_user uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'sign in first'; end if;
  perform public._end_link(auth.uid(), p_user);
end $$;

create function public.player_block(p_user uuid, p_on boolean) returns void
language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid();
begin
  if me is null then raise exception 'sign in first'; end if;
  if p_on then
    insert into public.blocks (by_user, user_id) values (me, p_user) on conflict do nothing;
    perform public._end_link(me, p_user);
  else
    delete from public.blocks where by_user = me and user_id = p_user;
  end if;
end $$;

create function public.my_friends() returns table (id uuid, username text, state text)
language sql stable security definer set search_path = public as $$
  select p.id, p.username::text, x.state from (
    select case when l.a = auth.uid() then l.b else l.a end as other,
           case when l.friends then 'friend' when l.asked_by = auth.uid() then 'asked_them' else 'asked_me' end as state
      from public.friend_links l where auth.uid() in (l.a, l.b)
    union all
    select user_id, 'blocked' from public.blocks where by_user = auth.uid()
  ) x join public.profiles p on p.id = x.other
  order by p.username limit 1000
$$;

-- ---------------------------------------------------------------------
-- Planned games: ask, answer, cancel
-- ---------------------------------------------------------------------
create function public.ask_match(p_user uuid, p_variant text, p_base int, p_inc int,
  p_rated boolean, p_starts timestamptz default null) returns uuid
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  mid uuid;
begin
  if me is null then raise exception 'sign in first'; end if;
  perform public._lock_user(me);
  if not public.are_friends(me, p_user) then raise exception 'only friends'; end if;
  if p_starts is not null and p_starts not between now() + interval '5 minutes' and now() + interval '60 days' then
    raise exception 'choose a time between 5 minutes and 60 days from now';
  end if;
  if (select count(*) from public.matches where from_user = me and status in ('asked', 'accepted')
       and starts_at > now() - interval '10 minutes') >= 20 then
    raise exception 'too many planned games';
  end if;
  -- A new "play now" replaces the one before it.
  if p_starts is null then
    update public.matches set status = 'cancelled'
     where from_user = me and to_user = p_user and at_once and status = 'asked';
  end if;
  insert into public.matches (from_user, to_user, variant, base_min, inc_sec, rated, at_once, starts_at)
  values (me, p_user, p_variant, p_base, p_inc, p_rated, p_starts is null, coalesce(p_starts, now()))
  returning id into mid;
  perform public._notice(p_user, 'match_asked', jsonb_build_object(
    'name', public._name_of(me), 'match', mid, 'now', p_starts is null), mid);
  return mid;
end $$;

create function public.answer_match(p_match uuid, p_yes boolean) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  m public.matches;
  u uuid;
begin
  select * into m from public.matches where id = p_match for update;
  if not found or m.to_user is distinct from me or m.status <> 'asked' then
    raise exception 'no such request';
  end if;
  if m.starts_at < now() - interval '10 minutes' then raise exception 'too late'; end if;
  update public.matches set status = case when p_yes then 'accepted' else 'refused' end,
    starts_at = case when at_once then now() else starts_at end where id = m.id;
  if not p_yes then return; end if;
  perform public._notice(m.from_user, 'match_accepted', jsonb_build_object(
    'name', public._name_of(me), 'match', m.id, 'now', m.at_once), m.id);
  if m.at_once then return; end if;
  foreach u in array array[m.from_user, m.to_user] loop
    if m.starts_at > now() + interval '12 minutes' then
      perform public._notice(u, 'match_soon', jsonb_build_object('match', m.id,
        'name', public._name_of(case when u = me then m.from_user else me end)),
        m.id, m.starts_at - interval '10 minutes');
    end if;
    perform public._notice(u, 'match_now', jsonb_build_object('match', m.id,
      'name', public._name_of(case when u = me then m.from_user else me end)), m.id, m.starts_at);
  end loop;
end $$;

create function public.cancel_match(p_match uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  m public.matches;
begin
  select * into m from public.matches where id = p_match for update;
  if not found or me is null or me not in (m.from_user, m.to_user) or m.status not in ('asked', 'accepted') then
    raise exception 'no such game';
  end if;
  update public.matches set status = 'cancelled' where id = m.id;
  delete from public.notices where match_id = m.id and sent_at is null;
  if m.status = 'accepted' then
    perform public._notice(case when me = m.from_user then m.to_user else m.from_user end,
      'match_cancelled', jsonb_build_object('name', public._name_of(me)), m.id);
  end if;
end $$;

-- What is still open: a game can be started from 10 minutes before until
-- 30 minutes after its time; a request to play now waits 10 minutes.
create function public.my_matches() returns table (id uuid, other uuid, username text, mine boolean,
  variant text, base_min int, inc_sec int, rated boolean, at_once boolean, starts_at timestamptz, status text)
language sql stable security definer set search_path = public as $$
  select m.id, p.id, p.username::text, m.from_user = auth.uid(), m.variant, m.base_min, m.inc_sec,
         m.rated, m.at_once, m.starts_at, m.status
    from public.matches m
    join public.profiles p on p.id = case when m.from_user = auth.uid() then m.to_user else m.from_user end
   where auth.uid() in (m.from_user, m.to_user) and m.status in ('asked', 'accepted')
     and m.starts_at > now() - (case when m.status = 'asked' then interval '10 minutes' else interval '30 minutes' end)
   order by m.starts_at limit 100
$$;

-- ---------------------------------------------------------------------
-- Leaderboard: the best settled ratings of one variant and speed. Ties are
-- broken, so no two players share a place.
-- ---------------------------------------------------------------------
create index ratings_top on public.ratings (perf, rating desc) where deviation <= 110;
create function public.leaderboard(p_perf text)
returns table (place bigint, id uuid, username text, rating int, games int)
language sql stable security definer set search_path = public as $$
  select row_number() over (order by r.rating desc, r.games desc, r.updated_at, r.user_id),
         p.id, p.username::text, round(r.rating)::int, r.games
    from public.ratings r join public.profiles p on p.id = r.user_id
   where r.perf = p_perf and r.deviation <= 110
     and not exists (select 1 from public.paused_accounts x where x.user_id = r.user_id)
     and not exists (select 1 from public.account_deletions x where x.user_id = r.user_id)
   order by r.rating desc, r.games desc, r.updated_at, r.user_id limit 100
$$;

-- ---------------------------------------------------------------------
-- An erased account that must stay for the accounts of others (it moved
-- money) also loses its friends, planned games and devices.
-- ---------------------------------------------------------------------
create function public._forget_social() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  delete from public.friend_links where new.id in (a, b);
  delete from public.blocks where new.id in (by_user, user_id);
  delete from public.matches where new.id in (from_user, to_user);
  delete from public.notices where user_id = new.id;
  delete from public.push_devices where user_id = new.id;
  return null;
end $$;
create trigger erased_forgets_social after update of banned_until on auth.users
  for each row when (new.email like '%@deleted.invalid') execute function public._forget_social();

-- ---------------------------------------------------------------------
-- Who may call what
-- ---------------------------------------------------------------------
revoke execute on function public._wake_notify(), public.claim_notices(), public._name_of(uuid),
  public._notice(uuid, text, jsonb, uuid, timestamptz), public._end_link(uuid, uuid),
  public.are_friends(uuid, uuid), public._forget_social() from public, anon, authenticated;
grant execute on function public.claim_notices() to service_role;
revoke execute on function public.save_push_device(text, text, text, text), public.forget_push_device(text),
  public.friend_ask(uuid), public.friend_answer(uuid, boolean), public.friend_remove(uuid),
  public.player_block(uuid, boolean), public.my_friends(),
  public.ask_match(uuid, text, int, int, boolean, timestamptz), public.answer_match(uuid, boolean),
  public.cancel_match(uuid), public.my_matches() from public, anon;
grant execute on function public.save_push_device(text, text, text, text), public.forget_push_device(text),
  public.friend_ask(uuid), public.friend_answer(uuid, boolean), public.friend_remove(uuid),
  public.player_block(uuid, boolean), public.my_friends(),
  public.ask_match(uuid, text, int, int, boolean, timestamptz), public.answer_match(uuid, boolean),
  public.cancel_match(uuid), public.my_matches() to authenticated;
revoke execute on function public.leaderboard(text) from public;
grant execute on function public.leaderboard(text) to anon, authenticated;

do $$ begin
  if exists (select 1 from pg_available_extensions where name = 'pg_cron')
     and exists (select 1 from pg_available_extensions where name = 'pg_net') then
    perform cron.schedule('send-notices', '* * * * *', $job$
      select net.http_post('https://pwasdcosnotwpaecyihl.supabase.co/functions/v1/notify/send')
       where exists (select 1 from public.notices where sent_at is null and send_at <= now()) $job$);
  end if;
end $$;
