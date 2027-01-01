-- Tournaments for real people: a smallest number of players, a clean start,
-- reminders, late entry to free Arenas, and everything a tournament page needs
-- in one question.

alter table public.tournaments
  add column min_players int not null default 2 check (min_players between 2 and 1000);

alter table public.notices drop constraint notices_kind_check;
alter table public.notices add constraint notices_kind_check check (kind in (
  'friend_asked', 'friend_accepted',
  'match_asked', 'match_accepted', 'match_cancelled', 'match_soon', 'match_now',
  'sponsor_waiting', 'sponsor_approved', 'sponsor_refused', 'invite_here',
  'tour_soon', 'tour_now', 'tour_cancelled'));

-- Entry closes at the start. Only a free Arena also takes people who are
-- late, until half of its time is over: there are no rounds to miss and no
-- money to give back.
create function public._entry_open(t public.tournaments) returns boolean
language sql stable set search_path = public as $$
  select case
    when t.starts_at > now() then t.status = 'scheduled'
    else t.status in ('scheduled', 'running') and t.format = 'arena' and t.fee_ugx = 0
         and now() < t.starts_at + make_interval(mins => t.duration_min) / 2
  end
$$;

-- The same as before, with the smallest number of players.
drop function public.create_tournament(text, text, text, text, int, int, timestamptz,
  int, int, int, bigint, bigint, int[], jsonb);
create function public.create_tournament(
  p_id text, p_name text, p_variant text, p_format text,
  p_base int, p_inc int, p_starts timestamptz, p_duration int,
  p_rounds int, p_max int, p_fee bigint, p_pool bigint, p_prizes int[],
  p_sponsor jsonb default null, p_min int default 2
) returns text
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  free boolean := public.is_owner(); -- the owner pays nothing
  creation bigint := (public.licheckers_fees() ->> 'creation')::bigint;
  sponsor bigint := public.sponsor_fee(p_sponsor);
begin
  if me is null then raise exception 'sign in first'; end if;
  if exists (select 1 from public.paused_accounts where user_id = me) then
    raise exception 'this account is paused';
  end if;
  if p_starts < now() + interval '30 minutes' then
    raise exception 'start at least 30 minutes from now';
  end if;
  if sponsor > 0 and p_starts < now() + interval '6 hours' then
    raise exception 'a sponsored tournament starts at least 6 hours from now';
  end if;
  if p_pool < (case when free then 0 else 10000 end) then
    raise exception 'the prize pool is at least 10000';
  end if;
  if p_min < 2 or p_min > p_max then
    raise exception 'the smallest number of players is wrong';
  end if;
  if not public._good_prizes(p_prizes) then
    raise exception 'prize shares must be whole numbers that add up to 100';
  end if;
  if not free then
    perform public._lock_user(me);
    if public.wallet_balance(me) < p_pool + creation + sponsor then
      raise exception 'not enough money in the wallet';
    end if;
  end if;
  insert into public.tournaments (id, host_id, name, variant, format, base_min,
    inc_sec, starts_at, duration_min, rounds, max_players, fee_ugx, pool_ugx,
    prize_percents, sponsor, min_players, funded_by)
  values (p_id, me, p_name, p_variant, p_format, p_base, p_inc, p_starts,
    p_duration, p_rounds, p_max, p_fee, p_pool, p_prizes, p_sponsor, p_min,
    case when free then 'platform' else 'host' end);
  if p_pool > 0 then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (case when free then null else me end, -p_pool, 'prize_pool', p_id);
  end if;
  if not free then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (me, -creation, 'creation_fee', p_id), (null, creation, 'creation_fee', p_id);
    if sponsor > 0 then
      insert into public.wallet_ledger (user_id, amount, kind, ref)
      values (me, -sponsor, 'sponsor_fee', p_id), (null, sponsor, 'sponsor_fee', p_id);
    end if;
  end if;
  return p_id;
end $$;

-- The same as before, with late entry and reminders.
create or replace function public.join_tournament(p_tournament text) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  t public.tournaments;
begin
  if me is null then raise exception 'sign in first'; end if;
  select * into t from public.tournaments where id = p_tournament for update;
  if not found or not public._entry_open(t) then
    raise exception 'this tournament is not open';
  end if;
  if exists (select 1 from public.tournament_entries
             where tournament_id = t.id and user_id = me and status = 'paid') then
    return; -- already in
  end if;
  if (t.fee_ugx > 0 or t.pool_ugx > 0)
     and exists (select 1 from public.paused_accounts where user_id = me) then
    raise exception 'this account is paused';
  end if;
  if (select count(*) from public.tournament_entries
      where tournament_id = t.id and status = 'paid') >= t.max_players then
    raise exception 'the tournament is full';
  end if;
  if t.fee_ugx > 0 then
    perform public._lock_user(me);
    if public.wallet_balance(me) < t.fee_ugx then
      raise exception 'not enough money in the wallet';
    end if;
    -- A second entry after a refund needs its own ref.
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (me, -t.fee_ugx, 'entry_fee',
            t.id || ':' || (select count(*) from public.wallet_ledger
                            where user_id = me and kind = 'entry_fee'
                              and ref like t.id || ':%'));
  end if;
  insert into public.tournament_entries (tournament_id, user_id, status, paid_ugx)
  values (t.id, me, 'paid', t.fee_ugx)
  on conflict (tournament_id, user_id)
  do update set status = 'paid', paid_ugx = excluded.paid_ugx;
  if t.starts_at > now() then
    if t.starts_at > now() + interval '12 minutes' then
      perform public._notice(me, 'tour_soon', jsonb_build_object('name', t.name, 'tour', t.id), null,
                             t.starts_at - interval '10 minutes');
    end if;
    perform public._notice(me, 'tour_now', jsonb_build_object('name', t.name, 'tour', t.id), null,
                           t.starts_at);
  end if;
end $$;

create or replace function public.leave_tournament(p_tournament text) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  t public.tournaments;
  e public.tournament_entries;
  n int;
begin
  select * into t from public.tournaments where id = p_tournament for update;
  if not found or t.status <> 'scheduled' or t.starts_at <= now() then
    raise exception 'too late to leave with a refund';
  end if;
  select * into e from public.tournament_entries
   where tournament_id = t.id and user_id = me and status = 'paid' for update;
  if not found then return; end if;
  update public.tournament_entries set status = 'refunded'
   where tournament_id = t.id and user_id = me;
  delete from public.notices where user_id = me and sent_at is null and data ->> 'tour' = t.id;
  if e.paid_ugx > 0 then
    select count(*) into n from public.wallet_ledger
     where user_id = me and kind = 'entry_refund' and ref like t.id || ':%';
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (me, e.paid_ugx, 'entry_refund', t.id || ':' || n);
  end if;
end $$;

create or replace function public._refund_tournament(t public.tournaments) returns void
language plpgsql security definer set search_path = public as $$
declare e record;
begin
  update public.tournaments set status = 'cancelled' where id = t.id;
  delete from public.notices n using public.tournament_entries x
   where x.tournament_id = t.id and n.user_id = x.user_id
     and n.sent_at is null and n.data ->> 'tour' = t.id;
  for e in select * from public.tournament_entries
            where tournament_id = t.id and status = 'paid' loop
    if e.paid_ugx > 0 then
      insert into public.wallet_ledger (user_id, amount, kind, ref)
      values (e.user_id, e.paid_ugx, 'entry_refund', t.id || ':cancel')
      on conflict do nothing;
    end if;
    update public.tournament_entries set status = 'refunded'
     where tournament_id = t.id and user_id = e.user_id;
    perform public._notice(e.user_id, 'tour_cancelled', jsonb_build_object('name', t.name, 'tour', t.id));
  end loop;
  if t.pool_ugx > 0 then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (case when t.funded_by = 'platform' then null else t.host_id end,
            t.pool_ugx, 'pool_return', t.id)
    on conflict do nothing;
  end if;
end $$;

-- The game server asks this at the start time, before the first game. Too
-- few players: everything is given back. Safe to ask again.
create function public.start_tournament(p_tournament text) returns text
language plpgsql security definer set search_path = public as $$
declare t public.tournaments;
begin
  select * into t from public.tournaments where id = p_tournament for update;
  if not found then return 'cancelled'; end if;
  if t.status <> 'scheduled' or t.starts_at > now() + interval '5 seconds' then
    return t.status;
  end if;
  if t.starts_at < now() - interval '15 minutes'
     or (select count(*) from public.tournament_entries
          where tournament_id = t.id and status = 'paid') < t.min_players then
    perform public._refund_tournament(t);
    return 'cancelled';
  end if;
  update public.tournaments set status = 'running' where id = t.id;
  return 'running';
end $$;

-- The same as before, but quiet when it was called off: the game server asks
-- again until it gets an answer.
create or replace function public.finish_tournament(p_tournament text, p_places jsonb)
returns void
language plpgsql security definer set search_path = public as $$
declare
  t public.tournaments;
  payer uuid;
  place record;
  prize bigint;
  paid bigint := 0;
  collected bigint;
  cut bigint;
begin
  select * into t from public.tournaments where id = p_tournament for update;
  if not found then raise exception 'no such tournament'; end if;
  -- Already done, or called off and refunded: nothing more to pay.
  if t.status in ('finished', 'cancelled') then return; end if;

  -- Fewer than two players really played: nobody won anything.
  if (select count(distinct x ->> 'user_id') from jsonb_array_elements(p_places) x) < 2 then
    perform public._refund_tournament(t);
    return;
  end if;
  -- One player, one place: 1, 2, 3... without gaps or shared places.
  if (select array_agg((x ->> 'rank')::int order by (x ->> 'rank')::int)
        is distinct from array_agg(n::int order by n)
        or count(distinct x ->> 'user_id') <> count(*)
      from jsonb_array_elements(p_places) with ordinality j (x, n)) then
    raise exception 'places must be 1, 2, 3... one player each';
  end if;

  payer := case when t.funded_by = 'platform' then null else t.host_id end;
  update public.tournaments set status = 'finished' where id = t.id;
  for place in select (x ->> 'user_id')::uuid as who, (x ->> 'rank')::int as rank,
                      (x ->> 'points')::int as points
                 from jsonb_array_elements(p_places) x loop
    prize := t.pool_ugx * coalesce(t.prize_percents[place.rank], 0) / 100;
    insert into public.tournament_results (tournament_id, user_id, rank, points, prize_ugx)
    values (t.id, place.who, place.rank, place.points, prize) on conflict do nothing;
    if prize > 0 then
      insert into public.wallet_ledger (user_id, amount, kind, ref)
      values (place.who, prize, 'prize', t.id) on conflict do nothing;
      paid := paid + prize;
    end if;
  end loop;

  -- Rounding leftovers and unreached places go back to who paid the pool.
  if t.pool_ugx > paid then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (payer, t.pool_ugx - paid, 'pool_return', t.id) on conflict do nothing;
  end if;
  select coalesce(sum(paid_ugx), 0) into collected
    from public.tournament_entries where tournament_id = t.id and status = 'paid';
  cut := case when payer is null then 0 else
    round(greatest(0, collected - t.pool_ugx)
          * (public.licheckers_fees() ->> 'cut_percent')::int / 100.0) end;
  if collected > cut then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (payer, collected - cut, 'host_payout', t.id) on conflict do nothing;
  end if;
  if cut > 0 then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (null, cut, 'platform_fee', t.id) on conflict do nothing;
  end if;
end $$;

-- The same as before, and also what never started: nobody was there, or the
-- game server was down for 15 minutes.
create or replace function public.refund_lost_tournaments() returns int
language plpgsql security definer set search_path = public as $$
declare t public.tournaments; n int := 0;
begin
  for t in select * from public.tournaments
            where (status = 'scheduled' and starts_at < now() - interval '15 minutes')
               or (status = 'running'
                   and starts_at + make_interval(mins => duration_min) < now() - interval '2 hours')
            for update skip locked loop
    perform public._refund_tournament(t);
    n := n + 1;
  end loop;
  return n;
end $$;

-- The open tournaments, the soonest first, then the last five finished ones.
create function public.tournament_list() returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(to_jsonb(x) - '{at,sponsor,sponsor_state,sponsor_note,funded_by}'::text[]), '[]') from (
    select t.*, (select count(*) from public.tournament_entries e
                  where e.tournament_id = t.id and e.status = 'paid') as joined,
           exists (select 1 from public.tournament_entries e
                    where e.tournament_id = t.id and e.status = 'paid'
                      and e.user_id = (select auth.uid())) as entered
      from ((select o.*, o.starts_at as at from public.tournaments o
              where o.status in ('scheduled', 'running') order by o.starts_at limit 50)
            union all
            (select f.*, 'infinity'::timestamptz as at from public.tournaments f
              where f.status = 'finished' order by f.starts_at desc limit 5)) t
     order by t.at, t.starts_at desc) x
$$;

-- One tournament: who made it, who entered, and the final table.
create function public.tournament_page(p_tournament text) returns jsonb
language sql stable security definer set search_path = public as $$
  select (to_jsonb(t) - '{sponsor,sponsor_state,sponsor_note,funded_by}'::text[]) || jsonb_build_object(
    'host', public._name_of(t.host_id),
    'joined', (select count(*) from public.tournament_entries e
                where e.tournament_id = t.id and e.status = 'paid'),
    'entered', exists (select 1 from public.tournament_entries e
                where e.tournament_id = t.id and e.status = 'paid' and e.user_id = (select auth.uid())),
    'entry_open', public._entry_open(t),
    'players', (select coalesce(jsonb_agg(jsonb_build_object('id', p.id, 'name', p.username, 'avatar', p.avatar)
                                order by p.created_at), '[]')
                  from (select p.id, p.username, p.avatar, e.created_at
                          from public.tournament_entries e join public.profiles p on p.id = e.user_id
                         where e.tournament_id = t.id and e.status = 'paid' and not public._hidden(p.id)
                         order by e.created_at limit 100) p),
    'results', (select coalesce(jsonb_agg(jsonb_build_object('id', r.user_id, 'name', p.username,
                                  'rank', r.rank, 'points', r.points, 'prize', r.prize_ugx)
                                order by r.rank), '[]')
                  from public.tournament_results r join public.profiles p on p.id = r.user_id
                 where r.tournament_id = t.id and r.rank <= 200))
  from public.tournaments t where t.id = p_tournament
$$;
create index tournaments_finished on public.tournaments (starts_at desc) where status = 'finished';

revoke execute on function public._entry_open(public.tournaments),
  public.start_tournament(text) from public, anon, authenticated;
grant execute on function public.start_tournament(text), public.finish_tournament(text, jsonb) to service_role;
revoke execute on function public.create_tournament(text, text, text, text, int, int, timestamptz,
  int, int, int, bigint, bigint, int[], jsonb, int) from public, anon;
grant execute on function public.create_tournament(text, text, text, text, int, int, timestamptz,
  int, int, int, bigint, bigint, int[], jsonb, int) to authenticated;
revoke execute on function public.tournament_list(), public.tournament_page(text) from public;
grant execute on function public.tournament_list(), public.tournament_page(text) to anon, authenticated;
