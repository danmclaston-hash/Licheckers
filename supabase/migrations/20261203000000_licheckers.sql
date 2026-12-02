-- Licheckers database: accounts, ratings, games, wallet, payments and
-- tournaments. This project belongs to Licheckers only: no table here is
-- shared with any other app.
--
-- Money rules, in plain words:
--  * Every shilling that moves is one row in wallet_ledger. A balance is
--    the sum of its rows. Rows are never edited or deleted.
--  * A row's (kind, ref, user_id) is unique, so the same payment or prize
--    can never be credited twice, even if a callback arrives twice.
--  * Money changes only through the functions below, inside one
--    transaction, with a lock per user so two requests cannot both spend
--    the same balance.
--  * The app can READ its own rows, but cannot write any money table.

create extension if not exists citext;

-- ---------------------------------------------------------------------
-- Accounts
-- ---------------------------------------------------------------------

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  username citext unique not null
    check (username ~ '^[A-Za-z0-9_]{3,20}$'),
  country text check (country ~ '^[A-Z]{2}$'),
  created_at timestamptz not null default now()
);

-- Private payout details: the real name and the mobile money number.
-- Only the owner can see them. Prizes are only sent to this number, and
-- the name is compared with the name the network has for the number.
create table public.payout_details (
  user_id uuid primary key references auth.users (id) on delete cascade,
  legal_name text not null check (length(legal_name) between 3 and 80),
  provider text not null check (provider in ('mtn', 'airtel', 'orange', 'mpesa')),
  msisdn text not null check (msisdn ~ '^[0-9]{9,15}$'),
  name_checked boolean not null default false,
  updated_at timestamptz not null default now()
);

-- A new sign-up gets a profile automatically (username from the sign-up
-- form, or a safe default the player can change).
create function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  wanted text := coalesce(new.raw_user_meta_data ->> 'username', '');
  name text;
begin
  if wanted !~ '^[A-Za-z0-9_]{3,20}$' then
    wanted := 'player_' || substr(replace(new.id::text, '-', ''), 1, 8);
  end if;
  name := wanted;
  while exists (select 1 from public.profiles where username = name) loop
    name := left(wanted, 15) || '_' || floor(random() * 9000 + 1000)::int;
  end loop;
  insert into public.profiles (id, username) values (new.id, name);
  return new;
end $$;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------
-- Ratings and games (written by the game server with the service key)
-- ---------------------------------------------------------------------

create table public.ratings (
  user_id uuid not null references auth.users (id) on delete cascade,
  perf text not null,                       -- "international/blitz"
  rating double precision not null default 1500,
  deviation double precision not null default 350,
  volatility double precision not null default 0.06,
  games int not null default 0,
  updated_at timestamptz not null default now(),
  primary key (user_id, perf)
);

create table public.games (
  id text primary key,
  variant text not null,
  white_id text not null,                   -- user id, or a guest id
  black_id text not null,
  white_name text not null,
  black_name text not null,
  base_min int not null,
  inc_sec int not null,
  rated boolean not null,
  result text not null,
  reason text not null,
  pdn text not null,
  tournament_id text,
  white_rating_before int, black_rating_before int,
  white_rating_after int, black_rating_after int,
  ended_at timestamptz not null default now()
);
create index games_white on public.games (white_id, ended_at desc);
create index games_black on public.games (black_id, ended_at desc);

-- ---------------------------------------------------------------------
-- Wallet and payments
-- ---------------------------------------------------------------------

create table public.wallet_ledger (
  id bigint generated always as identity primary key,
  user_id uuid references auth.users (id),  -- null = the platform's own account
  amount bigint not null check (amount <> 0), -- UGX; + money in, - money out
  kind text not null check (kind in (
    'deposit', 'withdrawal', 'withdrawal_reversal',
    'entry_fee', 'entry_refund', 'prize', 'prize_pool', 'pool_return',
    'host_payout', 'platform_fee', 'creation_fee', 'sponsor_fee')),
  ref text not null,                        -- payment id, tournament id...
  created_at timestamptz not null default now(),
  unique nulls not distinct (kind, ref, user_id)
);
create index ledger_user on public.wallet_ledger (user_id, created_at desc);

create table public.payments (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id),
  direction text not null check (direction in ('in', 'out')),
  provider text not null check (provider in ('mtn', 'airtel', 'orange', 'mpesa', 'sandbox')),
  msisdn text not null,
  amount bigint not null check (amount > 0),
  currency text not null default 'UGX',
  status text not null default 'pending'
    check (status in ('pending', 'success', 'failed')),
  provider_ref text,
  failure text,
  idempotency_key text unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index payments_user on public.payments (user_id, created_at desc);
create unique index payments_provider_ref on public.payments (provider, provider_ref)
  where provider_ref is not null;

create function public.wallet_balance(p_user uuid) returns bigint
language sql stable security definer set search_path = public as $$
  select coalesce(sum(amount), 0)::bigint from public.wallet_ledger where user_id = p_user
$$;

-- The caller's own balance (for the app).
create function public.my_balance() returns bigint
language sql stable security definer set search_path = public as $$
  select public.wallet_balance(auth.uid())
$$;

-- One user's money is changed by one transaction at a time.
create function public._lock_user(p_user uuid) returns void
language sql as $$
  select pg_advisory_xact_lock(hashtextextended('wallet:' || p_user::text, 0))
$$;

-- A deposit the provider has CONFIRMED (the edge function asks the
-- provider before calling this). Safe to call twice: credits once.
create function public.confirm_deposit(p_payment uuid, p_provider_ref text)
returns text
language plpgsql security definer set search_path = public as $$
declare p public.payments;
begin
  select * into p from public.payments where id = p_payment for update;
  if not found or p.direction <> 'in' then
    raise exception 'no such deposit';
  end if;
  if p.status = 'success' then return 'already'; end if;
  if p.status = 'failed' then raise exception 'deposit already failed'; end if;
  update public.payments
     set status = 'success', provider_ref = coalesce(p_provider_ref, provider_ref),
         updated_at = now()
   where id = p.id;
  insert into public.wallet_ledger (user_id, amount, kind, ref)
  values (p.user_id, p.amount, 'deposit', p.id::text)
  on conflict do nothing;
  return 'credited';
end $$;

create function public.fail_payment(p_payment uuid, p_reason text)
returns void
language plpgsql security definer set search_path = public as $$
declare p public.payments;
begin
  select * into p from public.payments where id = p_payment for update;
  if not found or p.status <> 'pending' then return; end if;
  update public.payments set status = 'failed', failure = left(p_reason, 200),
         updated_at = now() where id = p.id;
  -- A failed withdrawal gives the money back.
  if p.direction = 'out' then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (p.user_id, p.amount, 'withdrawal_reversal', p.id::text)
    on conflict do nothing;
  end if;
end $$;

create function public.confirm_withdrawal(p_payment uuid, p_provider_ref text)
returns void
language plpgsql security definer set search_path = public as $$
begin
  update public.payments
     set status = 'success', provider_ref = coalesce(p_provider_ref, provider_ref),
         updated_at = now()
   where id = p_payment and direction = 'out' and status = 'pending';
end $$;

-- Take money out: only to the player's own registered number, never more
-- than the balance. The money leaves the balance at once; if the provider
-- fails, fail_payment puts it back.
create function public.request_withdrawal(p_amount bigint, p_key text)
returns uuid
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  d public.payout_details;
  pid uuid;
begin
  if me is null then raise exception 'sign in first'; end if;
  if p_amount < 1000 then raise exception 'minimum withdrawal is 1000'; end if;
  select * into d from public.payout_details where user_id = me;
  if not found then raise exception 'add your payout details first'; end if;
  perform public._lock_user(me);
  if public.wallet_balance(me) < p_amount then
    raise exception 'not enough money in the wallet';
  end if;
  insert into public.payments (user_id, direction, provider, msisdn, amount, idempotency_key)
  values (me, 'out', d.provider, d.msisdn, p_amount, p_key)
  returning id into pid;
  insert into public.wallet_ledger (user_id, amount, kind, ref)
  values (me, -p_amount, 'withdrawal', pid::text);
  return pid;
end $$;

-- ---------------------------------------------------------------------
-- Tournaments
-- ---------------------------------------------------------------------

create function public._sum_ints(a int[]) returns int
language sql immutable as $$ select coalesce(sum(x), 0)::int from unnest(a) x $$;

create table public.tournaments (
  id text primary key,
  host_id uuid not null references auth.users (id),
  name text not null check (length(name) between 3 and 60),
  variant text not null,
  format text not null check (format in ('arena', 'swiss')),
  base_min int not null check (base_min between 0 and 180),
  inc_sec int not null check (inc_sec between 0 and 180),
  rated boolean not null default true,
  starts_at timestamptz not null,
  duration_min int not null check (duration_min between 10 and 300),
  rounds int not null default 5 check (rounds between 1 and 15),
  max_players int not null default 200 check (max_players between 2 and 1000),
  fee_ugx bigint not null default 0 check (fee_ugx >= 0),
  pool_ugx bigint not null default 0 check (pool_ugx >= 0),
  prize_percents int[] not null default '{100}',
  sponsor jsonb,
  status text not null default 'scheduled'
    check (status in ('scheduled', 'running', 'finished', 'cancelled')),
  created_at timestamptz not null default now(),
  check (public._sum_ints(prize_percents) = 100),
  check (duration_min <= 240)
);

create table public.tournament_entries (
  tournament_id text not null references public.tournaments (id),
  user_id uuid not null references auth.users (id),
  status text not null default 'paid' check (status in ('paid', 'refunded')),
  paid_ugx bigint not null default 0,
  created_at timestamptz not null default now(),
  primary key (tournament_id, user_id)
);

create table public.tournament_results (
  tournament_id text not null references public.tournaments (id),
  user_id uuid not null references auth.users (id),
  rank int not null,
  points int not null,
  prize_ugx bigint not null default 0,
  primary key (tournament_id, user_id)
);

-- Fees in UGX. Must match app/lib/src/tournament/tournament_rules.dart.
create function public.licheckers_fees() returns jsonb language sql immutable as $$
  select jsonb_build_object('creation', 3700, 'cut_percent', 15,
                            'theme', 15000, 'pieces', 3000)
$$;

-- The sponsor look fee, worked out here (never trusted from the app):
-- one sponsor = theme fee, half-and-half = two theme fees, + pieces add-ons.
create function public.sponsor_fee(p_sponsor jsonb) returns bigint
language sql immutable as $$
  select case coalesce(p_sponsor ->> 'mode', 'none')
    when 'single' then 15000 + case when (p_sponsor ->> 'piecesA')::boolean then 3000 else 0 end
    when 'half' then 30000
      + case when (p_sponsor ->> 'piecesA')::boolean then 3000 else 0 end
      + case when (p_sponsor ->> 'piecesB')::boolean then 3000 else 0 end
    else 0 end::bigint
$$;

-- Create a tournament. The host pays the prize pool now (it is locked
-- until the end) plus the creation and sponsor fees.
create function public.create_tournament(
  p_id text, p_name text, p_variant text, p_format text,
  p_base int, p_inc int, p_starts timestamptz, p_duration int,
  p_rounds int, p_max int, p_fee bigint, p_pool bigint, p_prizes int[],
  p_sponsor jsonb default null
) returns text
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  fees jsonb := public.licheckers_fees();
  p_sponsor_fee bigint := public.sponsor_fee(p_sponsor);
  total bigint := p_pool + (fees ->> 'creation')::bigint + p_sponsor_fee;
begin
  if me is null then raise exception 'sign in first'; end if;
  if p_starts < now() + interval '30 minutes' then
    raise exception 'start at least 30 minutes from now';
  end if;
  if p_sponsor_fee > 0 and p_starts < now() + interval '6 hours' then
    raise exception 'a sponsored tournament starts at least 6 hours from now';
  end if;
  if p_pool < 10000 then raise exception 'the prize pool is at least 10000'; end if;
  perform public._lock_user(me);
  if public.wallet_balance(me) < total then
    raise exception 'not enough money in the wallet';
  end if;
  insert into public.tournaments (id, host_id, name, variant, format, base_min,
    inc_sec, starts_at, duration_min, rounds, max_players, fee_ugx, pool_ugx,
    prize_percents, sponsor)
  values (p_id, me, p_name, p_variant, p_format, p_base, p_inc, p_starts,
    p_duration, p_rounds, p_max, p_fee, p_pool, p_prizes, p_sponsor);
  if p_pool > 0 then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (me, -p_pool, 'prize_pool', p_id);
  end if;
  insert into public.wallet_ledger (user_id, amount, kind, ref)
  values (me, -(fees ->> 'creation')::bigint, 'creation_fee', p_id),
         (null, (fees ->> 'creation')::bigint, 'creation_fee', p_id);
  if p_sponsor_fee > 0 then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (me, -p_sponsor_fee, 'sponsor_fee', p_id),
           (null, p_sponsor_fee, 'sponsor_fee', p_id);
  end if;
  return p_id;
end $$;

-- Enter a tournament, paying the entry fee from the wallet.
create function public.join_tournament(p_tournament text) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  t public.tournaments;
begin
  if me is null then raise exception 'sign in first'; end if;
  select * into t from public.tournaments where id = p_tournament for update;
  if not found or t.status <> 'scheduled' then
    raise exception 'this tournament is not open';
  end if;
  if exists (select 1 from public.tournament_entries
             where tournament_id = t.id and user_id = me and status = 'paid') then
    return; -- already in
  end if;
  if (select count(*) from public.tournament_entries
      where tournament_id = t.id and status = 'paid') >= t.max_players then
    raise exception 'the tournament is full';
  end if;
  perform public._lock_user(me);
  if t.fee_ugx > 0 then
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

-- Leave before the start: the entry fee comes back in full.
create function public.leave_tournament(p_tournament text) returns void
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  t public.tournaments;
  e public.tournament_entries;
  n int;
begin
  select * into t from public.tournaments where id = p_tournament for update;
  if not found or t.status <> 'scheduled' then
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

-- The host cancels before the start: every player and the host get
-- everything back (the creation fee is kept).
create function public.cancel_tournament(p_tournament text) returns void
language plpgsql security definer set search_path = public as $$
declare
  t public.tournaments;
  e record;
begin
  select * into t from public.tournaments where id = p_tournament for update;
  if not found or t.host_id <> auth.uid() or t.status <> 'scheduled' then
    raise exception 'only the host can cancel, before the start';
  end if;
  update public.tournaments set status = 'cancelled' where id = t.id;
  for e in select * from public.tournament_entries
            where tournament_id = t.id and status = 'paid' and paid_ugx > 0 loop
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (e.user_id, e.paid_ugx, 'entry_refund', t.id || ':cancel')
    on conflict do nothing;
    update public.tournament_entries set status = 'refunded'
     where tournament_id = t.id and user_id = e.user_id;
  end loop;
  if t.pool_ugx > 0 then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (t.host_id, t.pool_ugx, 'pool_return', t.id)
    on conflict do nothing;
  end if;
end $$;

-- The game server reports the final table (service key only). Prizes go
-- to the places in prize_percents; places nobody reached go back to the
-- host. The host receives the entry fees minus the platform's 15% of the
-- host's profit (profit = entries - prize pool, never below 0).
create function public.finish_tournament(p_tournament text, p_places jsonb)
returns void
language plpgsql security definer set search_path = public as $$
declare
  t public.tournaments;
  place jsonb;
  i int;
  prize bigint;
  paid bigint := 0;
  collected bigint;
  profit bigint;
  cut bigint;
  pct int;
begin
  select * into t from public.tournaments where id = p_tournament for update;
  if not found then raise exception 'no such tournament'; end if;
  if t.status = 'finished' then return; end if; -- already done: no double pay
  if t.status = 'cancelled' then raise exception 'cancelled'; end if;
  update public.tournaments set status = 'finished' where id = t.id;

  for place in select * from jsonb_array_elements(p_places) loop
    i := (place ->> 'rank')::int;
    prize := 0;
    if i between 1 and coalesce(array_length(t.prize_percents, 1), 0) then
      pct := t.prize_percents[i];
      prize := t.pool_ugx * pct / 100;
    end if;
    insert into public.tournament_results (tournament_id, user_id, rank, points, prize_ugx)
    values (t.id, (place ->> 'user_id')::uuid, i, (place ->> 'points')::int, prize)
    on conflict do nothing;
    if prize > 0 then
      insert into public.wallet_ledger (user_id, amount, kind, ref)
      values ((place ->> 'user_id')::uuid, prize, 'prize', t.id)
      on conflict do nothing;
      paid := paid + prize;
    end if;
  end loop;

  -- Rounding leftovers and unreached places go back to the host.
  if t.pool_ugx - paid > 0 then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (t.host_id, t.pool_ugx - paid, 'pool_return', t.id)
    on conflict do nothing;
  end if;

  select coalesce(sum(paid_ugx), 0) into collected
    from public.tournament_entries where tournament_id = t.id and status = 'paid';
  profit := greatest(0, collected - t.pool_ugx);
  cut := round(profit * (public.licheckers_fees() ->> 'cut_percent')::int / 100.0);
  if collected - cut > 0 then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (t.host_id, collected - cut, 'host_payout', t.id)
    on conflict do nothing;
  end if;
  if cut > 0 then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (null, cut, 'platform_fee', t.id)
    on conflict do nothing;
  end if;
end $$;

-- ---------------------------------------------------------------------
-- Who may do what (Row Level Security)
-- ---------------------------------------------------------------------

alter table public.profiles enable row level security;
alter table public.payout_details enable row level security;
alter table public.ratings enable row level security;
alter table public.games enable row level security;
alter table public.wallet_ledger enable row level security;
alter table public.payments enable row level security;
alter table public.tournaments enable row level security;
alter table public.tournament_entries enable row level security;
alter table public.tournament_results enable row level security;

-- Public: names, ratings, games, tournaments and their tables.
create policy "read profiles" on public.profiles for select using (true);
create policy "edit own profile" on public.profiles for update
  using (id = auth.uid()) with check (id = auth.uid());
create policy "read ratings" on public.ratings for select using (true);
create policy "read games" on public.games for select using (true);
create policy "read tournaments" on public.tournaments for select using (true);
create policy "read entries" on public.tournament_entries for select using (true);
create policy "read results" on public.tournament_results for select using (true);

-- Private: only the owner.
create policy "own payout details" on public.payout_details for all
  using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "own ledger" on public.wallet_ledger for select
  using (user_id = auth.uid());
create policy "own payments" on public.payments for select
  using (user_id = auth.uid());

-- The app may never write money tables directly: only the functions above.
revoke insert, update, delete on public.wallet_ledger, public.payments,
  public.ratings, public.games, public.tournaments, public.tournament_entries,
  public.tournament_results from anon, authenticated;

-- Server-only functions.
revoke execute on function public.confirm_deposit(uuid, text) from public, anon, authenticated;
revoke execute on function public.fail_payment(uuid, text) from public, anon, authenticated;
revoke execute on function public.confirm_withdrawal(uuid, text) from public, anon, authenticated;
revoke execute on function public.finish_tournament(text, jsonb) from public, anon, authenticated;
revoke execute on function public.wallet_balance(uuid) from public, anon, authenticated;
revoke execute on function public._lock_user(uuid) from public, anon, authenticated;
-- request_withdrawal is called by the edge function WITH the player's token,
-- so it knows who is asking; the app itself never calls it.
revoke execute on function public.request_withdrawal(bigint, text) from public, anon;

grant execute on function public.my_balance() to authenticated;
grant execute on function public.create_tournament(text, text, text, text, int, int,
  timestamptz, int, int, int, bigint, bigint, int[], jsonb) to authenticated;
grant execute on function public.join_tournament(text) to authenticated;
grant execute on function public.leave_tournament(text) to authenticated;
grant execute on function public.cancel_tournament(text) to authenticated;
grant execute on function public.request_withdrawal(bigint, text) to authenticated;
