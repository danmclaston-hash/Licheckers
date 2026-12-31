-- Money safety, found by attacking our own rules:
--  * prize shares like {300,-200} added up to 100 and created money;
--  * tournaments never became "running", so a losing player or host could
--    leave or cancel after the start and get the money back;
--  * a tournament the game server lost paid the players' fees to the host;
--  * test money could reach another player through a tournament and then be
--    withdrawn as real money.

-- ---------------------------------------------------------------------
-- Test money or real money: one switch for the whole platform
-- ---------------------------------------------------------------------
-- 'test': every deposit and withdrawal is simulated, nothing is real.
-- 'live': real networks only. The two can never mix.
create table public.platform (
  one boolean primary key default true check (one),
  money text not null default 'test' check (money in ('test', 'live')),
  reconciled_at timestamptz not null default now()
);
insert into public.platform default values;
alter table public.platform enable row level security;
revoke all on public.platform from anon, authenticated;
grant select on public.platform to anon, authenticated;
grant all on public.platform to service_role;
create policy "everyone sees the money mode" on public.platform for select using (true);

-- Going live removes all test money and everything bought with it. Run by
-- hand in the SQL editor, once, when the networks and the licence are ready.
create function public.go_live() returns void
language plpgsql security definer set search_path = public as $$
begin
  if (select money from public.platform) = 'live' then raise exception 'already live'; end if;
  delete from public.tournament_results where true;
  delete from public.tournament_entries where true;
  delete from public.tournaments where true;
  delete from public.wallet_ledger where true;
  delete from public.payments where true;
  update public.platform set money = 'live' where one;
end $$;

-- ---------------------------------------------------------------------
-- Tournament rules the database must hold, whatever the app sends
-- ---------------------------------------------------------------------
create function public._good_prizes(a int[]) returns boolean
language sql immutable set search_path = public as $$
  select a is not null and cardinality(a) between 1 and 20
     and array_position(a, null) is null
     and (select bool_and(x between 1 and 100) and sum(x) = 100 from unnest(a) x)
     -- a better place never gets less
     and a = (select array_agg(x order by x desc) from unnest(a) x)
$$;
alter table public.tournaments
  add constraint good_prizes check (public._good_prizes(prize_percents)),
  add constraint good_id check (id ~ '^[A-Za-z0-9-]{1,40}$'),
  add constraint good_money check (fee_ugx <= 1000000 and pool_ugx <= 100000000),
  add constraint small_sponsor check (sponsor is null or octet_length(sponsor::text) <= 4000);

-- The platform can pay for a tournament itself (the owner's events). Its
-- money then comes from and returns to the platform's account.
alter table public.tournaments
  add column funded_by text not null default 'host' check (funded_by in ('host', 'platform'));

-- ---------------------------------------------------------------------
-- The owner
-- ---------------------------------------------------------------------
-- Exactly one person. Set by hand with SQL (never from the app):
--   insert into public.owner (user_id) values ('<the user id>');
create table public.owner (
  one boolean primary key default true check (one),
  user_id uuid not null references auth.users (id)
);
alter table public.owner enable row level security;
revoke all on public.owner from anon, authenticated;
grant all on public.owner to service_role;

create function public.is_owner() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.owner where user_id = auth.uid())
$$;

-- Accounts the owner has paused while looking into them: no paid
-- tournaments and no withdrawals. Playing for fun stays possible.
create table public.paused_accounts (
  user_id uuid primary key references auth.users (id) on delete cascade,
  reason text not null check (length(reason) between 3 and 300),
  created_at timestamptz not null default now()
);
alter table public.paused_accounts enable row level security;
revoke all on public.paused_accounts from anon, authenticated;
grant select on public.paused_accounts to authenticated;
grant all on public.paused_accounts to service_role;
create policy "see own pause" on public.paused_accounts for select
  to authenticated using (user_id = (select auth.uid()));

-- ---------------------------------------------------------------------
-- Tournaments again, with the rules above
-- ---------------------------------------------------------------------
create or replace function public.create_tournament(
  p_id text, p_name text, p_variant text, p_format text,
  p_base int, p_inc int, p_starts timestamptz, p_duration int,
  p_rounds int, p_max int, p_fee bigint, p_pool bigint, p_prizes int[],
  p_sponsor jsonb default null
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
    prize_percents, sponsor, funded_by)
  values (p_id, me, p_name, p_variant, p_format, p_base, p_inc, p_starts,
    p_duration, p_rounds, p_max, p_fee, p_pool, p_prizes, p_sponsor,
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

create or replace function public.join_tournament(p_tournament text) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  t public.tournaments;
begin
  if me is null then raise exception 'sign in first'; end if;
  select * into t from public.tournaments where id = p_tournament for update;
  if not found or t.status <> 'scheduled' or t.starts_at <= now() then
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
  if e.paid_ugx > 0 then
    select count(*) into n from public.wallet_ledger
     where user_id = me and kind = 'entry_refund' and ref like t.id || ':%';
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (me, e.paid_ugx, 'entry_refund', t.id || ':' || n);
  end if;
end $$;

-- Give everything back: every entry fee to its player, the pool to whoever
-- paid it. (The creation fee is kept only when the host cancels.)
create function public._refund_tournament(t public.tournaments) returns void
language plpgsql security definer set search_path = public as $$
declare e record;
begin
  update public.tournaments set status = 'cancelled' where id = t.id;
  for e in select * from public.tournament_entries
            where tournament_id = t.id and status = 'paid' loop
    if e.paid_ugx > 0 then
      insert into public.wallet_ledger (user_id, amount, kind, ref)
      values (e.user_id, e.paid_ugx, 'entry_refund', t.id || ':cancel')
      on conflict do nothing;
    end if;
    update public.tournament_entries set status = 'refunded'
     where tournament_id = t.id and user_id = e.user_id;
  end loop;
  if t.pool_ugx > 0 then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (case when t.funded_by = 'platform' then null else t.host_id end,
            t.pool_ugx, 'pool_return', t.id)
    on conflict do nothing;
  end if;
end $$;

create or replace function public.cancel_tournament(p_tournament text) returns void
language plpgsql security definer set search_path = public as $$
declare t public.tournaments;
begin
  select * into t from public.tournaments where id = p_tournament for update;
  if not found or t.host_id is distinct from auth.uid()
     or t.status <> 'scheduled' or t.starts_at <= now() then
    raise exception 'only the host can cancel, before the start';
  end if;
  perform public._refund_tournament(t);
end $$;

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
  if t.status = 'finished' then return; end if; -- already done: no double pay
  if t.status = 'cancelled' then raise exception 'cancelled'; end if;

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

-- A tournament nobody finished (the game server was down): everything back,
-- two hours after it should have ended. Runs every 15 minutes.
create function public.refund_lost_tournaments() returns int
language plpgsql security definer set search_path = public as $$
declare t public.tournaments; n int := 0;
begin
  for t in select * from public.tournaments
            where status in ('scheduled', 'running')
              and starts_at + make_interval(mins => duration_min) < now() - interval '2 hours'
            for update skip locked loop
    perform public._refund_tournament(t);
    n := n + 1;
  end loop;
  return n;
end $$;
create index tournaments_open on public.tournaments (starts_at)
  where status in ('scheduled', 'running');

-- ---------------------------------------------------------------------
-- Withdrawals
-- ---------------------------------------------------------------------
-- What may be taken out now: prizes wait 24 hours, so an unfair win can
-- still be stopped.
create or replace function public._withdrawable(p_user uuid) returns bigint
language sql stable security definer set search_path = public as $$
  select greatest(0, public.wallet_balance(p_user) - coalesce((
    select sum(amount) from public.wallet_ledger
     where user_id = p_user and kind = 'prize'
       and created_at > now() - interval '24 hours'), 0))::bigint
$$;
create function public.my_withdrawable() returns bigint
language sql stable security definer set search_path = public as $$
  select public._withdrawable(auth.uid())
$$;

-- Deleting an account: only money worth the smallest withdrawal blocks it,
-- and never test money.
create or replace function public._deletion_blocker(p_user uuid) returns text
language sql stable security definer set search_path = public as $$
  select case
    when exists (select 1 from public.owner where user_id = p_user)
      then 'the owner cannot be deleted'
    when exists (select 1 from public.payments
                 where user_id = p_user and status = 'pending')
      then 'a payment is still in progress'
    when exists (select 1 from public.tournaments
                 where host_id = p_user and status in ('scheduled', 'running'))
      then 'finish or cancel your tournaments first'
    when exists (select 1 from public.tournament_entries e
                 join public.tournaments t on t.id = e.tournament_id
                 where e.user_id = p_user and e.status = 'paid'
                   and t.status in ('scheduled', 'running'))
      then 'leave your tournaments first'
    when (select money from public.platform) = 'live'
         and public.wallet_balance(p_user) >= 1000
      then 'withdraw your money first'
  end
$$;

-- Only the payments function (service key) may start a withdrawal: when the
-- app could call this itself, money could leave the balance without ever
-- being sent.
drop function public.request_withdrawal(bigint, text);
create function public.request_withdrawal(p_user uuid, p_amount bigint, p_key text)
returns uuid
language plpgsql security definer set search_path = public as $$
declare
  d public.payout_details;
  pid uuid;
begin
  if p_amount < 1000 then raise exception 'minimum withdrawal is 1000'; end if;
  perform public._lock_user(p_user);
  -- The same request twice (a double tap, a retry) is one withdrawal.
  select id into pid from public.payments where idempotency_key = p_key and user_id = p_user;
  if found then return pid; end if;
  if exists (select 1 from public.paused_accounts where user_id = p_user) then
    raise exception 'this account is paused';
  end if;
  select * into d from public.payout_details where user_id = p_user;
  if not found then raise exception 'add your payout details first'; end if;
  if (select money from public.platform) = 'live'
     and d.changed_at > now() - make_interval(hours => public.payout_hold_hours()) then
    raise exception 'payout details changed recently';
  end if;
  if public.wallet_balance(p_user) < p_amount then
    raise exception 'not enough money in the wallet';
  end if;
  if public._withdrawable(p_user) < p_amount then
    raise exception 'new prizes wait 24 hours';
  end if;
  insert into public.payments (user_id, direction, provider, msisdn, amount, idempotency_key)
  values (p_user, 'out', d.provider, d.msisdn, p_amount, p_key)
  returning id into pid;
  insert into public.wallet_ledger (user_id, amount, kind, ref)
  values (p_user, -p_amount, 'withdrawal', pid::text);
  return pid;
end $$;

-- A network may say "failed" first and "paid" later. The money really
-- arrived, so it must be credited.
create or replace function public.confirm_deposit(p_payment uuid, p_provider_ref text)
returns text
language plpgsql security definer set search_path = public as $$
declare p public.payments;
begin
  select * into p from public.payments where id = p_payment for update;
  if not found or p.direction <> 'in' then raise exception 'no such deposit'; end if;
  if p.status = 'success' then return 'already'; end if;
  update public.payments
     set status = 'success', failure = null,
         provider_ref = coalesce(p_provider_ref, provider_ref), updated_at = now()
   where id = p.id;
  insert into public.wallet_ledger (user_id, amount, kind, ref)
  values (p.user_id, p.amount, 'deposit', p.id::text) on conflict do nothing;
  return 'credited';
end $$;

-- The number's network and country are kept with every payment.
alter table public.payments add column country text not null default 'UG'
  check (country ~ '^[A-Z]{2}$');
alter table public.payout_details add column country text not null default 'UG'
  check (country ~ '^[A-Z]{2}$');
-- Set when the request goes to the network, so it can never go twice.
alter table public.payments add column sent_at timestamptz;
create index payments_waiting on public.payments (created_at) where status = 'pending';

-- "May I check the waiting payments now?" Yes at most once a minute.
create function public.claim_reconcile() returns boolean
language plpgsql security definer set search_path = public as $$
begin
  update public.platform set reconciled_at = now()
   where one and reconciled_at < now() - interval '55 seconds';
  return found;
end $$;

-- ---------------------------------------------------------------------
-- Who may call what
-- ---------------------------------------------------------------------
revoke execute on function
  public.go_live(), public.claim_reconcile(), public._good_prizes(int[]),
  public._refund_tournament(public.tournaments), public.refund_lost_tournaments(),
  public.request_withdrawal(uuid, bigint, text)
  from public, anon, authenticated;
revoke execute on function public.is_owner(), public.my_withdrawable() from public, anon;
grant execute on function public.is_owner(), public.my_withdrawable() to authenticated;
grant execute on function public.request_withdrawal(uuid, bigint, text) to service_role;
grant execute on function public._good_prizes(int[]), public.claim_reconcile() to service_role;

do $$ begin
  if exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    create extension if not exists pg_cron;
    perform cron.schedule('refund-lost-tournaments', '*/15 * * * *',
                          'select public.refund_lost_tournaments()');
  end if;
  -- Ask the networks about payments whose answer never came.
  if exists (select 1 from pg_available_extensions where name = 'pg_net') then
    create extension if not exists pg_net;
    perform cron.schedule('check-waiting-payments', '*/2 * * * *', $job$
      select net.http_post('https://pwasdcosnotwpaecyihl.supabase.co/functions/v1/payments/reconcile')
       where exists (select 1 from public.payments where status = 'pending') $job$);
  end if;
end $$;
