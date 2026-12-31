-- Profile pictures, a public page for every player, reports about a name or
-- picture, and switching an account off for a while.

alter table public.profiles
  add column avatar text
    check (avatar ~ '^[0-9a-f-]{36}/[0-9a-z]{16,40}\.jpg$'),
  add column avatar_at timestamptz,
  add column deactivated_at timestamptz;
create index profiles_new_pictures on public.profiles (avatar_at desc) where avatar is not null;

-- Switched off, or leaving: nobody else sees this player.
create function public._hidden(p_user uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.profiles where id = p_user and deactivated_at is not null)
      or exists (select 1 from public.account_deletions where user_id = p_user)
$$;
alter policy "read profiles" on public.profiles
  using (deactivated_at is null or id = (select auth.uid()));

-- ---------------------------------------------------------------------
-- Pictures
-- ---------------------------------------------------------------------

-- Files nobody uses any more. SQL cannot delete files; the function "tidy"
-- does it, called by the job at the end of this file.
create table public.file_trash (
  bucket text not null,
  path text not null,
  at timestamptz not null default now(),
  primary key (bucket, path)
);
alter table public.file_trash enable row level security;
revoke all on public.file_trash from anon, authenticated;
grant all on public.file_trash to service_role;

-- Every picture file of this player except the one in use.
create function public._trash_pictures(p_user uuid, p_keep text) returns void
language plpgsql security definer set search_path = public as $$
begin
  insert into public.file_trash (bucket, path)
  select 'avatars', name from storage.objects
   where bucket_id = 'avatars' and name like p_user || '/%' and name is distinct from p_keep
  on conflict do nothing;
end $$;

-- The app makes the picture small (256 x 256) before it sends it, which also
-- removes hidden data such as the place where the photo was taken.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('avatars', 'avatars', true, 102400, array['image/jpeg'])
on conflict (id) do nothing;
create function public.my_picture_files() returns bigint
language sql stable security definer set search_path = public as $$
  select count(*) from storage.objects
   where bucket_id = 'avatars' and owner_id = auth.uid()::text
$$;
create policy "add own picture" on storage.objects for insert to authenticated
  with check (bucket_id = 'avatars'
    and name ~ ('^' || (select auth.uid()) || '/[0-9a-z]{16,40}\.jpg$')
    and public.my_picture_files() < 20);

-- Use this uploaded file as my picture; null: no picture.
create function public.set_picture(p_path text) returns void
language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid();
begin
  if me is null then raise exception 'sign in first'; end if;
  if p_path is not null then
    if exists (select 1 from public.owner_log where about = me
               and action = 'picture removed' and at > now() - interval '30 days') then
      raise exception 'no new picture for 30 days';
    end if;
    if not exists (select 1 from storage.objects where bucket_id = 'avatars'
                   and name = p_path and owner_id = me::text)
       or exists (select 1 from public.file_trash where bucket = 'avatars' and path = p_path) then
      raise exception 'no such picture';
    end if;
  end if;
  update public.profiles set avatar = p_path,
    avatar_at = case when p_path is not null then now() end where id = me;
  perform public._trash_pictures(me, p_path);
end $$;
create index owner_log_about on public.owner_log (about, at desc);

-- ---------------------------------------------------------------------
-- The public page of a player
-- ---------------------------------------------------------------------
create function public.player_card(p_user uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'id', p.id, 'name', p.username, 'avatar', p.avatar, 'since', p.created_at,
    'ratings', (select coalesce(jsonb_object_agg(r.perf,
        jsonb_build_array(round(r.rating), r.deviation > 110, r.games)), '{}')
      from public.ratings r where r.user_id = p.id),
    'won', g.won, 'drawn', g.drawn, 'lost', g.lost)
  from public.profiles p
  cross join lateral (
    select count(*) filter (where x.points = 1) as won,
           count(*) filter (where x.points = 0) as drawn,
           count(*) filter (where x.points = -1) as lost
      from (
        select case result when 'whiteWins' then 1 when 'blackWins' then -1 else 0 end as points
          from public.games where white_id = p.id::text
        union all
        select case result when 'whiteWins' then -1 when 'blackWins' then 1 else 0 end
          from public.games where black_id = p.id::text) x
  ) g
  where p.id = p_user and p.name_chosen
    and (p.id = (select auth.uid()) or not public._hidden(p.id))
$$;

-- The lists show the picture too, and leave out players who are hidden.
drop function public.find_players(text);
create function public.find_players(p_start text)
returns table (id uuid, username text, avatar text)
language sql stable security definer set search_path = public as $$
  select p.id, p.username::text, p.avatar from public.profiles p
   where auth.uid() is not null and p.name_chosen
     and p_start ~ '^[A-Za-z0-9_]{3,20}$'
     and lower(p.username::text) like replace(lower(p_start), '_', '\_') || '%'
     and p.id <> auth.uid()
     and not public._hidden(p.id)
   order by length(p.username::text), p.username limit 10
$$;

drop function public.my_friends();
create function public.my_friends() returns table (id uuid, username text, state text, avatar text)
language sql stable security definer set search_path = public as $$
  select p.id, p.username::text, x.state, p.avatar from (
    select case when l.a = auth.uid() then l.b else l.a end as other,
           case when l.friends then 'friend' when l.asked_by = auth.uid() then 'asked_them' else 'asked_me' end as state
      from public.friend_links l where auth.uid() in (l.a, l.b)
    union all
    select user_id, 'blocked' from public.blocks where by_user = auth.uid()
  ) x join public.profiles p on p.id = x.other
  where x.state = 'blocked' or not public._hidden(p.id)
  order by p.username limit 1000
$$;

drop function public.leaderboard(text);
create function public.leaderboard(p_perf text)
returns table (place bigint, id uuid, username text, rating int, games int, avatar text)
language sql stable security definer set search_path = public as $$
  select row_number() over (order by r.rating desc, r.games desc, r.updated_at, r.user_id),
         p.id, p.username::text, round(r.rating)::int, r.games, p.avatar
    from public.ratings r join public.profiles p on p.id = r.user_id
   where r.perf = p_perf and r.deviation <= 110 and p.deactivated_at is null
     and not exists (select 1 from public.paused_accounts x where x.user_id = r.user_id)
     and not exists (select 1 from public.account_deletions x where x.user_id = r.user_id)
   order by r.rating desc, r.games desc, r.updated_at, r.user_id limit 100
$$;

-- Asking a hidden player is like asking nobody.
create function public._ask_visible() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if public._hidden(case when new.asked_by = new.a then new.b else new.a end) then
    raise exception 'no such player';
  end if;
  return new;
end $$;
create trigger friend_links_visible before insert on public.friend_links
  for each row execute function public._ask_visible();

-- ---------------------------------------------------------------------
-- Reports about a name or a picture (no game needed)
-- ---------------------------------------------------------------------
alter table public.reports drop constraint reports_reason_check;
alter table public.reports add constraint reports_reason_check
  check (reason in ('cheating', 'abuse', 'other', 'picture', 'name'));

create function public.report_profile(p_user uuid, p_reason text) returns void
language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid();
begin
  if me is null then raise exception 'sign in first'; end if;
  if p_reason not in ('picture', 'name') or p_user = me
     or not exists (select 1 from public.profiles where id = p_user) then
    raise exception 'no such player';
  end if;
  if (select count(*) from public.reports
      where reporter = me and created_at > now() - interval '1 day') >= 10 then
    raise exception 'too many reports today';
  end if;
  -- One open report per person and reason; a closed one can be opened again.
  insert into public.reports (reporter, about, game_id, reason)
  values (me, p_user, p_reason, p_reason)
  on conflict (reporter, about, game_id) do update
    set closed_at = null, created_at = now() where reports.closed_at is not null;
end $$;

-- For the owner: the reported names and pictures first, then the newest
-- pictures.
create function public.owner_pictures() returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  perform public._owner_only();
  return (select coalesce(jsonb_agg(x), '[]') from (
    select p.id, p.username, p.avatar, coalesce(r.pictures, 0) as pictures, coalesce(r.names, 0) as names
      from public.profiles p
      left join (select about, count(*) filter (where reason = 'picture') as pictures,
                        count(*) filter (where reason = 'name') as names
                   from public.reports
                  where closed_at is null and reason in ('picture', 'name') group by about) r
        on r.about = p.id
     where p.avatar is not null or r.about is not null
     order by coalesce(r.pictures + r.names, 0) desc, p.avatar_at desc nulls last limit 100) x);
end $$;

-- Remove the picture, or say that name and picture are fine.
create function public.owner_picture_answer(p_user uuid, p_remove boolean) returns void
language plpgsql security definer set search_path = public as $$
begin
  perform public._owner_only();
  if p_remove then
    update public.profiles set avatar = null, avatar_at = null where id = p_user and avatar is not null;
    if found then
      insert into public.owner_log (action, about) values ('picture removed', p_user);
      perform public._trash_pictures(p_user, null);
    end if;
  end if;
  update public.reports set closed_at = now()
   where about = p_user and closed_at is null and reason in ('picture', 'name')
     and (p_remove is false or reason = 'picture');
end $$;

-- ---------------------------------------------------------------------
-- Switching an account off, and on again
-- ---------------------------------------------------------------------

-- A tournament that needs this player, or null.
create function public._tournament_blocker(p_user uuid) returns text
language sql stable security definer set search_path = public as $$
  select case
    when exists (select 1 from public.tournaments
                 where host_id = p_user and status in ('scheduled', 'running'))
      then 'finish or cancel your tournaments first'
    when exists (select 1 from public.tournament_entries e
                 join public.tournaments t on t.id = e.tournament_id
                 where e.user_id = p_user and e.status = 'paid'
                   and t.status in ('scheduled', 'running'))
      then 'leave your tournaments first'
  end
$$;
create or replace function public._deletion_blocker(p_user uuid) returns text
language sql stable security definer set search_path = public as $$
  select case
    when exists (select 1 from public.owner where user_id = p_user)
      then 'the owner cannot be deleted'
    when exists (select 1 from public.payments
                 where user_id = p_user and status = 'pending')
      then 'a payment is still in progress'
    when public._tournament_blocker(p_user) is not null
      then public._tournament_blocker(p_user)
    when (select money from public.platform) = 'live'
         and public.wallet_balance(p_user) >= 1000
      then 'withdraw your money first'
  end
$$;

-- Everything is kept; the player is only hidden and gets no messages.
create function public.deactivate_account() returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  why text;
begin
  if me is null then raise exception 'sign in first'; end if;
  perform public._lock_user(me);
  why := public._tournament_blocker(me);
  if why is not null then raise exception '%', why; end if;
  update public.profiles set deactivated_at = now() where id = me and deactivated_at is null;
  if not found then return; end if;
  delete from public.push_devices where user_id = me;
  -- Friends must not wait for a game that will not happen.
  delete from public.notices n using public.matches m
   where n.match_id = m.id and n.sent_at is null
     and me in (m.from_user, m.to_user) and m.status in ('asked', 'accepted');
  perform public._notice(case when me = m.from_user then m.to_user else m.from_user end,
      'match_cancelled', jsonb_build_object('name', public._name_of(me)), m.id)
    from public.matches m
   where me in (m.from_user, m.to_user) and m.status = 'accepted' and m.starts_at > now();
  update public.matches set status = 'cancelled'
   where me in (from_user, to_user) and status in ('asked', 'accepted');
  delete from public.notices where user_id = me and sent_at is null;
end $$;

create function public.reactivate_account() returns void
language sql security definer set search_path = public as $$
  update public.profiles set deactivated_at = null where id = auth.uid()
$$;

-- ---------------------------------------------------------------------
-- An erased player leaves no picture behind
-- ---------------------------------------------------------------------
create or replace function public._forget_social() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  delete from public.friend_links where new.id in (a, b);
  delete from public.blocks where new.id in (by_user, user_id);
  delete from public.matches where new.id in (from_user, to_user);
  delete from public.notices where user_id = new.id;
  delete from public.push_devices where user_id = new.id;
  update public.profiles set avatar = null, avatar_at = null, deactivated_at = null where id = new.id;
  perform public._trash_pictures(new.id, null);
  return null;
end $$;
create function public._profile_gone() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform public._trash_pictures(old.id, null);
  return null;
end $$;
create trigger profiles_gone after delete on public.profiles
  for each row execute function public._profile_gone();

-- ---------------------------------------------------------------------
-- Who may call what
-- ---------------------------------------------------------------------
revoke execute on function public._hidden(uuid), public._trash_pictures(uuid, text),
  public._ask_visible(), public._tournament_blocker(uuid), public._profile_gone()
  from public, anon, authenticated;
revoke execute on function public.my_picture_files(), public.set_picture(text),
  public.find_players(text), public.my_friends(), public.report_profile(uuid, text),
  public.owner_pictures(), public.owner_picture_answer(uuid, boolean),
  public.deactivate_account(), public.reactivate_account() from public, anon;
grant execute on function public.my_picture_files(), public.set_picture(text),
  public.find_players(text), public.my_friends(), public.report_profile(uuid, text),
  public.owner_pictures(), public.owner_picture_answer(uuid, boolean),
  public.deactivate_account(), public.reactivate_account() to authenticated;
revoke execute on function public.leaderboard(text), public.player_card(uuid) from public;
grant execute on function public.leaderboard(text), public.player_card(uuid) to anon, authenticated;

do $$ begin
  if exists (select 1 from pg_available_extensions where name = 'pg_cron')
     and exists (select 1 from pg_available_extensions where name = 'pg_net') then
    perform cron.schedule('tidy-files', '*/20 * * * *', $job$
      select net.http_post('https://pwasdcosnotwpaecyihl.supabase.co/functions/v1/tidy')
       where exists (select 1 from public.file_trash) $job$);
  end if;
end $$;
