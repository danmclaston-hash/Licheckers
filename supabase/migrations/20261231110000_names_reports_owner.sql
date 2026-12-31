-- Unique names, a 10-day goodbye, reports, and what only the owner may see.

-- ---------------------------------------------------------------------
-- Names
-- ---------------------------------------------------------------------
-- username is unique (capital letters make no difference). A new Google
-- account starts as player_xxxxxxxx and chooses its name at first sign-in.
alter table public.profiles add column name_chosen boolean not null default false;
update public.profiles set name_chosen = username not like 'player\_%';

-- Old names stay blocked for 90 days, so nobody can pretend to be the
-- player who just changed theirs.
create table public.old_names (
  name citext primary key,
  user_id uuid references auth.users (id) on delete set null,
  free_after timestamptz not null default now() + interval '90 days'
);
alter table public.old_names enable row level security;
revoke all on public.old_names from anon, authenticated;
grant all on public.old_names to service_role;

-- Why a name cannot be used, or null when it is free.
create function public._name_problem(p_name text, p_user uuid) returns text
language sql stable security definer set search_path = public as $$
  select case
    when p_name is null or p_name !~ '^[A-Za-z0-9_]{3,20}$' then 'name rule'
    when lower(p_name) ~ '^(player_|deleted_|guest)|admin|licheckers|moderator|support|official|^owner$|^mtn|^airtel'
      then 'name reserved'
    when exists (select 1 from public.profiles
                 where username = p_name::citext and id is distinct from p_user)
      or exists (select 1 from public.old_names
                 where name = p_name::citext and free_after > now()
                   and user_id is distinct from p_user)
      then 'name taken'
  end
$$;

create function public.name_problem(p_name text) returns text
language sql stable security definer set search_path = public as $$
  select public._name_problem(p_name, auth.uid())
$$;

create function public.set_username(p_name text) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  why text := public._name_problem(p_name, me);
  old public.profiles;
begin
  if me is null then raise exception 'sign in first'; end if;
  if why is not null then raise exception '%', why; end if;
  select * into old from public.profiles where id = me for update;
  if old.username = p_name::citext and old.name_chosen then
    update public.profiles set username = p_name where id = me; -- only capitals
    return;
  end if;
  if old.name_chosen then
    if exists (select 1 from public.old_names where user_id = me
               and free_after > now() + interval '60 days') then
      raise exception 'one new name every 30 days';
    end if;
    insert into public.old_names (name, user_id) values (old.username, me)
    on conflict (name) do update set user_id = excluded.user_id, free_after = excluded.free_after;
  end if;
  delete from public.old_names where name = p_name::citext;
  begin
    update public.profiles set username = p_name, name_chosen = true where id = me;
  exception when unique_violation then raise exception 'name taken';
  end;
end $$;

-- Names change only through set_username.
drop policy "edit own profile" on public.profiles;
revoke insert, update, delete on public.profiles from anon, authenticated;

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  wanted text := new.raw_user_meta_data ->> 'username';
begin
  if public._name_problem(wanted, new.id) is null then
    insert into public.profiles (id, username, name_chosen) values (new.id, wanted, true)
    on conflict (username) do nothing; -- two people asked at the same moment
    if found then return new; end if;
  end if;
  insert into public.profiles (id, username)
  values (new.id, 'player_' || right(replace(new.id::text, '-', ''), 13));
  return new;
end $$;

-- Find a player by the start of the name (never the whole list).
create index profiles_name_start on public.profiles (lower(username::text) text_pattern_ops);
create function public.find_players(p_start text)
returns table (id uuid, username text)
language sql stable security definer set search_path = public as $$
  select p.id, p.username::text from public.profiles p
   where auth.uid() is not null and p.name_chosen
     and p_start ~ '^[A-Za-z0-9_]{3,20}$'
     and lower(p.username::text) like replace(lower(p_start), '_', '\_') || '%'
     and p.id <> auth.uid()
     and not exists (select 1 from public.account_deletions d where d.user_id = p.id)
   order by length(p.username::text), p.username limit 10
$$;

-- ---------------------------------------------------------------------
-- Leaving: 10 days, and an email on the way
-- ---------------------------------------------------------------------
alter table public.account_deletions
  alter column delete_after set default now() + interval '10 days';

-- Emails wait here until the email service (Brevo) is connected; then one
-- small job sends the rows with sent_at null. Unsent rows go after 30 days,
-- because an erased person's address must not stay.
create table public.email_outbox (
  id bigint generated always as identity primary key,
  to_email text not null,
  kind text not null check (kind in ('deletion_requested', 'deletion_cancelled', 'account_deleted')),
  data jsonb not null default '{}',
  created_at timestamptz not null default now(),
  sent_at timestamptz
);
create index email_outbox_waiting on public.email_outbox (id) where sent_at is null;
alter table public.email_outbox enable row level security;
revoke all on public.email_outbox from anon, authenticated;
grant all on public.email_outbox to service_role;

create function public._mail(p_user uuid, p_kind text, p_data jsonb default '{}') returns void
language sql security definer set search_path = public as $$
  insert into public.email_outbox (to_email, kind, data)
  select email, p_kind, p_data from auth.users
   where id = p_user and email is not null and email not like '%@deleted.invalid'
$$;

create or replace function public.request_account_deletion() returns timestamptz
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  why text;
  due timestamptz;
begin
  if me is null then raise exception 'sign in first'; end if;
  perform public._lock_user(me);
  why := public._deletion_blocker(me);
  if why is not null then raise exception '%', why; end if;
  insert into public.account_deletions (user_id) values (me)
  on conflict (user_id) do nothing;
  select delete_after into due from public.account_deletions where user_id = me;
  if found then perform public._mail(me, 'deletion_requested', jsonb_build_object('on', due)); end if;
  return due;
end $$;

create or replace function public.cancel_account_deletion() returns void
language plpgsql security definer set search_path = public as $$
begin
  delete from public.account_deletions where user_id = auth.uid();
  if found then perform public._mail(auth.uid(), 'deletion_cancelled'); end if;
end $$;

create or replace function public.erase_due_accounts() returns int
language plpgsql security definer set search_path = public as $$
declare r record; n int := 0;
begin
  for r in select user_id from public.account_deletions
            where delete_after <= now() order by delete_after limit 500
            for update skip locked loop
    perform public._lock_user(r.user_id);
    if public._deletion_blocker(r.user_id) is null then
      perform public._mail(r.user_id, 'account_deleted');
      perform public._erase_account(r.user_id);
      n := n + 1;
    end if;
  end loop;
  delete from public.email_outbox where created_at < now() - interval '30 days';
  delete from public.old_names where free_after < now();
  return n;
end $$;

-- ---------------------------------------------------------------------
-- Fair play: what the server measured, and what players report
-- ---------------------------------------------------------------------
-- Thinking time of each player's moves, in tenths of a second (from the
-- server's clock, so the app cannot change it).
alter table public.games add column white_times int[], add column black_times int[];

create table public.reports (
  id bigint generated always as identity primary key,
  reporter uuid not null default auth.uid() references auth.users (id) on delete cascade,
  about uuid not null references auth.users (id) on delete cascade,
  game_id text not null,
  reason text not null check (reason in ('cheating', 'abuse', 'other')),
  created_at timestamptz not null default now(),
  closed_at timestamptz,
  unique (reporter, about, game_id)
);
create index reports_open on public.reports (created_at desc) where closed_at is null;
create index reports_about on public.reports (about);
alter table public.reports enable row level security;
revoke all on public.reports from anon, authenticated;
grant all on public.reports to service_role;

-- Only about the opponent, only in a game you both played, at most 10 a day.
create function public.report_player(p_game text, p_reason text) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  g public.games;
  other text;
begin
  if me is null then raise exception 'sign in first'; end if;
  select * into g from public.games where id = p_game;
  if not found or me::text not in (g.white_id, g.black_id) then raise exception 'no such game'; end if;
  other := case when g.white_id = me::text then g.black_id else g.white_id end;
  if other !~ '^[0-9a-f-]{36}$' then raise exception 'guests cannot be reported'; end if;
  if (select count(*) from public.reports
      where reporter = me and created_at > now() - interval '1 day') >= 10 then
    raise exception 'too many reports today';
  end if;
  insert into public.reports (reporter, about, game_id, reason)
  values (me, other::uuid, p_game, p_reason) on conflict do nothing;
end $$;

-- ---------------------------------------------------------------------
-- The owner's pages. Every function checks is_owner() itself.
-- ---------------------------------------------------------------------
create table public.owner_log (
  id bigint generated always as identity primary key,
  at timestamptz not null default now(),
  action text not null,
  about uuid,
  note text
);
alter table public.owner_log enable row level security;
revoke all on public.owner_log from anon, authenticated;
grant all on public.owner_log to service_role;

create function public._owner_only() returns void
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_owner() then
    raise exception 'owner only' using errcode = '42501';
  end if;
end $$;

create function public.owner_overview() returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  perform public._owner_only();
  return jsonb_build_object(
    'money', (select money from public.platform),
    'players', (select count(*) from public.profiles),
    'new_week', (select count(*) from public.profiles where created_at > now() - interval '7 days'),
    'games_day', (select count(*) from public.games where ended_at > now() - interval '1 day'),
    'games_all', (select count(*) from public.games),
    'tournaments_open', (select count(*) from public.tournaments where status in ('scheduled', 'running')),
    -- What the platform owes its players: this much must really be in the
    -- MTN and Airtel accounts once money is live.
    'owed', (select coalesce(sum(amount), 0) from public.wallet_ledger where user_id is not null)
            + (select coalesce(sum(pool_ugx), 0) from public.tournaments where status in ('scheduled', 'running'))
            + (select coalesce(sum(e.paid_ugx), 0) from public.tournament_entries e
                 join public.tournaments t on t.id = e.tournament_id
                where e.status = 'paid' and t.status in ('scheduled', 'running')),
    'earned', (select coalesce(sum(amount), 0) from public.wallet_ledger where user_id is null),
    'deposits', (select coalesce(sum(amount), 0) from public.payments where direction = 'in' and status = 'success'),
    'withdrawals', (select coalesce(sum(amount), 0) from public.payments where direction = 'out' and status = 'success'),
    'pending', (select count(*) from public.payments where status = 'pending'),
    'reports', (select count(*) from public.reports where closed_at is null),
    'paused', (select count(*) from public.paused_accounts),
    'leaving', (select count(*) from public.account_deletions),
    'emails_waiting', (select count(*) from public.email_outbox where sent_at is null));
end $$;

create function public.owner_payments() returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  perform public._owner_only();
  return (select coalesce(jsonb_agg(x), '[]') from (
    select p.id, pr.username, p.direction, p.provider, p.country,
           '…' || right(p.msisdn, 3) as number, p.amount, p.status, p.failure, p.created_at
      from public.payments p left join public.profiles pr on pr.id = p.user_id
     order by p.created_at desc limit 100) x);
end $$;

-- Who needs a closer look. These are only hints, never proof: strong
-- honest players also win a lot. The owner opens the games, the app checks
-- them with the engine, and a person decides.
--   steady  - thinks the same time on every move (people do not)
--   winrate - wins almost everything against rated players
--   pair    - most rated games against one same player (sharing points)
create function public.owner_fair_play() returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  perform public._owner_only();
  return (
    with recent as (
      select id, white_times as thinking, rated, result, white_id as me, black_id as other, 0 as side
        from public.games where ended_at > now() - interval '60 days'
      union all
      select id, black_times, rated, result, black_id, white_id, 1
        from public.games where ended_at > now() - interval '60 days'
    ), mine as (
      select * from recent where me ~ '^[0-9a-f-]{36}$'
    ), times as (
      -- skip the first 4 moves (openings) and the forced instant replies
      select m.me, m.id, stddev_samp(x.t) / nullif(avg(x.t), 0) as spread
        from mine m cross join lateral unnest(m.thinking) with ordinality x (t, n)
       where x.n > 4 and x.t > 3
       group by m.me, m.id having count(*) >= 10
    ), pairs as (
      select me, max(n) as same from (
        select me, other, count(*) n from mine where rated group by me, other) q group by me
    ), stats as (
      select m.me::uuid as id, count(*) as games,
             count(*) filter (where m.rated) as rated,
             round(100.0 * count(*) filter (where m.rated and m.result =
               case m.side when 0 then 'whiteWins' else 'blackWins' end)
               / nullif(count(*) filter (where m.rated), 0)) as win_percent,
             (select round(avg(spread)::numeric, 2) from times t where t.me = m.me) as spread,
             (select same from pairs p where p.me = m.me) as same_opponent,
             (select count(*) from public.reports r
               where r.about = m.me::uuid and r.closed_at is null) as reports
        from mine m group by m.me
    ), flagged as (
      select s.*, array_remove(array[
        case when s.spread < 0.35 then 'steady' end,
        case when s.rated >= 15 and s.win_percent >= 90 then 'winrate' end,
        case when s.rated >= 10 and s.same_opponent > s.rated * 0.6 then 'pair' end,
        case when s.reports > 0 then 'reported' end], null) as flags
        from stats s
    )
    select coalesce(jsonb_agg(x order by x.weight desc, x.reports desc), '[]') from (
      select f.*, p.username, cardinality(f.flags) as weight,
             exists (select 1 from public.paused_accounts a where a.user_id = f.id) as paused,
             (select coalesce(jsonb_agg(g), '[]') from (
                select id, variant, pdn, white_id = f.id::text as white, ended_at from public.games
                 where white_id = f.id::text or black_id = f.id::text
                 order by ended_at desc limit 5) g) as games_list
        from flagged f join public.profiles p on p.id = f.id
       where cardinality(f.flags) > 0
          or exists (select 1 from public.paused_accounts a where a.user_id = f.id)
       order by cardinality(f.flags) desc limit 50) x);
end $$;

create function public.owner_pause(p_user uuid, p_reason text) returns void
language plpgsql security definer set search_path = public as $$
begin
  perform public._owner_only();
  if exists (select 1 from public.owner where user_id = p_user) then
    raise exception 'you cannot pause yourself';
  end if;
  insert into public.paused_accounts (user_id, reason) values (p_user, p_reason)
  on conflict (user_id) do update set reason = excluded.reason;
  insert into public.owner_log (action, about, note) values ('pause', p_user, p_reason);
end $$;

-- Everything looked fine (or is settled): play on, and close the reports.
create function public.owner_clear(p_user uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  perform public._owner_only();
  delete from public.paused_accounts where user_id = p_user;
  update public.reports set closed_at = now() where about = p_user and closed_at is null;
  insert into public.owner_log (action, about) values ('clear', p_user);
end $$;

revoke execute on function
  public._name_problem(text, uuid), public._mail(uuid, text, jsonb), public._owner_only()
  from public, anon, authenticated;
revoke execute on function
  public.name_problem(text), public.set_username(text), public.find_players(text),
  public.report_player(text, text), public.owner_overview(), public.owner_payments(),
  public.owner_fair_play(), public.owner_pause(uuid, text), public.owner_clear(uuid)
  from public, anon;
grant execute on function
  public.name_problem(text), public.set_username(text), public.find_players(text),
  public.report_player(text, text), public.owner_overview(), public.owner_payments(),
  public.owner_fair_play(), public.owner_pause(uuid, text), public.owner_clear(uuid)
  to authenticated;
