-- Money tests. Each block raises an error if something is wrong.
\set ON_ERROR_STOP on
set client_min_messages = warning;
update public.platform set money = 'live'; -- the strict rules

create function pg_temp.as_user(u text) returns void language sql as $$
  select set_config('request.jwt.claim.sub', u, false)
$$;
create function pg_temp.bal(u text) returns bigint language sql as $$
  select public.wallet_balance(u::uuid)
$$;
create function pg_temp.expect(ok boolean, what text) returns void
language plpgsql as $$ begin if not ok then raise exception 'FAILED: %', what; end if; end $$;
create function pg_temp.deposit(u text, amount bigint, net text default 'airtel')
returns uuid language plpgsql as $$
declare pid uuid;
begin
  insert into public.payments (user_id, direction, provider, msisdn, amount)
  values (u::uuid, 'in', net, '256700000000', amount) returning id into pid;
  perform public.confirm_deposit(pid, 'ref-' || pid);
  return pid;
end $$;

-- Users: a host and three players.
insert into auth.users (id, raw_user_meta_data) values
  ('00000000-0000-0000-0000-00000000000a', '{"username": "host"}'),
  ('00000000-0000-0000-0000-000000000001', '{"username": "amina"}'),
  ('00000000-0000-0000-0000-000000000002', '{"username": "kato"}'),
  ('00000000-0000-0000-0000-000000000003', '{"username": "bad name!"}');

select pg_temp.expect((select count(*) = 4 from public.profiles), 'profiles made on sign-up');
select pg_temp.expect((select username::text like 'player_%' from public.profiles
  where id = '00000000-0000-0000-0000-000000000003'), 'bad username replaced');

-- Deposits credit once, even when confirmed twice.
do $$
declare pid uuid;
begin
  pid := pg_temp.deposit('00000000-0000-0000-0000-000000000001', 20000);
  perform public.confirm_deposit(pid, 'again');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-000000000001') = 20000,
    'deposit credited exactly once');
end $$;
select pg_temp.deposit('00000000-0000-0000-0000-000000000002', 20000);
select pg_temp.deposit('00000000-0000-0000-0000-00000000000a', 100000);

-- Withdrawals: need payout details, never more than the balance, and a
-- failed one gives the money back.
do $$
declare pid uuid; failed boolean := false;
begin
  perform pg_temp.as_user('00000000-0000-0000-0000-000000000001');
  begin
    perform public.request_withdrawal(auth.uid(), 5000, 'k1');
  exception when others then failed := true;
  end;
  perform pg_temp.expect(failed, 'no withdrawal without payout details');
  insert into public.payout_details (user_id, legal_name, provider, msisdn)
  values ('00000000-0000-0000-0000-000000000001', 'Amina Nakato', 'airtel', '256750000001');
  -- New details: withdrawals wait 48 hours (stops a thief who changes the number).
  failed := false;
  begin
    perform public.request_withdrawal(auth.uid(), 5000, 'k0');
  exception when others then failed := sqlerrm like '%changed recently%';
  end;
  perform pg_temp.expect(failed, 'withdrawal held after new payout details');
  -- Pretend two days have passed (the trigger stops the app doing this).
  alter table public.payout_details disable trigger payout_details_touch;
  update public.payout_details set changed_at = now() - interval '3 days';
  alter table public.payout_details enable trigger payout_details_touch;
  update public.payout_details set changed_at = now() - interval '9 days'
   where user_id = '00000000-0000-0000-0000-000000000001';
  perform pg_temp.expect((select changed_at between now() - interval '4 days' and now() - interval '2 days'
    from public.payout_details), 'changing only the date does not move it');
  failed := false;
  begin
    perform public.request_withdrawal(auth.uid(), 999999, 'k2');
  exception when others then failed := true;
  end;
  perform pg_temp.expect(failed, 'cannot withdraw more than the balance');
  pid := public.request_withdrawal(auth.uid(), 5000, 'k3');
  perform pg_temp.expect(pid = public.request_withdrawal(auth.uid(), 5000, 'k3'),
    'the same request twice is one withdrawal');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-000000000001') = 15000,
    'withdrawal leaves the balance at once');
  perform public.fail_payment(pid, 'network down');
  perform public.fail_payment(pid, 'twice');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-000000000001') = 20000,
    'failed withdrawal refunded once');
  -- Changing the number starts a new hold.
  update public.payout_details set msisdn = '256750000099';
  failed := false;
  begin
    perform public.request_withdrawal(auth.uid(), 5000, 'k9');
  exception when others then failed := sqlerrm like '%changed recently%';
  end;
  perform pg_temp.expect(failed, 'new number starts a new hold');
end $$;

-- A tournament: host pays pool + creation fee; two players pay 5000 each.
do $$
begin
  perform pg_temp.as_user('00000000-0000-0000-0000-00000000000a');
  perform public.create_tournament('T1', 'Friday Blitz', 'english', 'arena', 3, 2,
    now() + interval '1 hour', 60, 5, 50, 5000, 10000, '{70,30}', null);
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-00000000000a')
    = 100000 - 10000 - 3700, 'host paid pool + creation fee');
  perform pg_temp.as_user('00000000-0000-0000-0000-000000000001');
  perform public.join_tournament('T1');
  perform public.join_tournament('T1'); -- twice: pays once
  perform pg_temp.as_user('00000000-0000-0000-0000-000000000002');
  perform public.join_tournament('T1');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-000000000001') = 15000,
    'entry fee paid once');
  -- Kato leaves before the start and comes back: refunded, then pays again.
  perform public.leave_tournament('T1');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-000000000002') = 20000,
    'leaving before the start refunds');
  perform public.join_tournament('T1');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-000000000002') = 15000,
    'joining again pays again');
end $$;

-- The server finishes it: Amina 1st (70% of 10000), Kato 2nd (30%).
-- Entries 10000, pool 10000, profit 0, so no platform cut: host gets 10000.
do $$
begin
  perform public.finish_tournament('T1', '[
    {"user_id": "00000000-0000-0000-0000-000000000001", "rank": 1, "points": 9},
    {"user_id": "00000000-0000-0000-0000-000000000002", "rank": 2, "points": 6}]');
  perform public.finish_tournament('T1', '[
    {"user_id": "00000000-0000-0000-0000-000000000001", "rank": 1, "points": 9}]');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-000000000001') = 15000 + 7000,
    'winner paid once');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-000000000002') = 15000 + 3000,
    'second place paid');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-00000000000a')
    = 100000 - 10000 - 3700 + 10000, 'host gets entries (no profit, no cut)');
  perform pg_temp.expect((select coalesce(sum(amount), 0) from public.wallet_ledger
    where user_id is null and kind = 'platform_fee') = 0, 'no cut without profit');
end $$;

-- Profit case: 4 entries of 5000 = 20000 against a 10000 pool: profit 10000,
-- platform cut 15% = 1500, host gets 18500. One prize place unreached
-- (only 2 players in the table) goes back to the host.
do $$
declare h0 bigint;
begin
  insert into auth.users (id) values
    ('00000000-0000-0000-0000-000000000004'), ('00000000-0000-0000-0000-000000000005');
  perform pg_temp.deposit('00000000-0000-0000-0000-000000000004', 5000);
  perform pg_temp.deposit('00000000-0000-0000-0000-000000000005', 5000);
  perform pg_temp.as_user('00000000-0000-0000-0000-00000000000a');
  perform public.create_tournament('T2', 'Saturday Rapid', 'russian', 'swiss', 10, 5,
    now() + interval '2 hours', 120, 5, 50, 5000, 10000, '{50,30,20}', null);
  h0 := pg_temp.bal('00000000-0000-0000-0000-00000000000a');
  perform pg_temp.as_user('00000000-0000-0000-0000-000000000001'); perform public.join_tournament('T2');
  perform pg_temp.as_user('00000000-0000-0000-0000-000000000002'); perform public.join_tournament('T2');
  perform pg_temp.as_user('00000000-0000-0000-0000-000000000004'); perform public.join_tournament('T2');
  perform pg_temp.as_user('00000000-0000-0000-0000-000000000005'); perform public.join_tournament('T2');
  perform public.finish_tournament('T2', '[
    {"user_id": "00000000-0000-0000-0000-000000000004", "rank": 1, "points": 12},
    {"user_id": "00000000-0000-0000-0000-000000000005", "rank": 2, "points": 3}]');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-000000000004') = 5000,
    'winner gets 50% of the pool');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-00000000000a')
    = h0 + 2000 + 18500, 'host: unreached prizes back + entries minus 15% of profit');
  perform pg_temp.expect((select sum(amount) from public.wallet_ledger
    where user_id is null and kind = 'platform_fee') = 1500, 'platform cut 15% of profit');
end $$;

-- Sponsor fee is worked out on the server, and needs 6 hours notice.
do $$
declare failed boolean := false; h0 bigint;
begin
  perform pg_temp.as_user('00000000-0000-0000-0000-00000000000a');
  begin
    perform public.create_tournament('T3', 'Sponsored', 'english', 'arena', 3, 2,
      now() + interval '1 hour', 60, 5, 50, 0, 10000, '{100}',
      '{"mode": "single", "nameA": "Kiosk", "piecesA": true}');
  exception when others then failed := true;
  end;
  perform pg_temp.expect(failed, 'sponsored needs 6 hours');
  perform pg_temp.deposit('00000000-0000-0000-0000-00000000000a', 200000);
  h0 := pg_temp.bal('00000000-0000-0000-0000-00000000000a');
  perform public.create_tournament('T3', 'Sponsored', 'english', 'arena', 3, 2,
    now() + interval '7 hours', 60, 5, 50, 0, 10000, '{100}',
    '{"mode": "single", "nameA": "Kiosk", "piecesA": true}');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-00000000000a')
    = h0 - 10000 - 3700 - 160000, 'strip 120000 + pieces 40000 charged');
  perform public.cancel_tournament('T3');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-00000000000a')
    = h0 - 3700, 'cancel returns the pool, and the sponsor fee when nobody looked at it yet');
end $$;

-- ---- Attacks ----
create function pg_temp.fails(cmd text, why text) returns boolean language plpgsql as $$
begin execute cmd; return false;
exception when others then
  if sqlerrm like '%' || why || '%' then return true; end if;
  raise exception 'wrong reason: %', sqlerrm;
end $$;
do $$
declare
  h text := '00000000-0000-0000-0000-00000000000a';
  k text := '00000000-0000-0000-0000-000000000002';
  make text := $q$select public.create_tournament('%s', 'Attack', 'english', 'arena', 3, 2,
    now() + interval '1 hour', 60, 5, 50, 5000, 10000, '%s', null)$q$;
  p text; k0 bigint; h0 bigint;
begin
  perform pg_temp.as_user(h);
  foreach p in array array['{300,-200}', '{100,0}', '{30,70}', '{50,49}', '{}', '{100,null}'] loop
    perform pg_temp.expect(pg_temp.fails(format(make, 'A1', p), 'prize shares'), 'prizes refused: ' || p);
  end loop;
  perform pg_temp.expect(pg_temp.fails(format(make, 'A%', '{100}'), 'good_id'), 'strange id refused');
  execute format(make, 'A2', '{100}');
  perform pg_temp.as_user(k);
  perform public.join_tournament('A2');
  update public.tournaments set starts_at = now() - interval '10 minutes' where id = 'A2';
  perform pg_temp.expect(pg_temp.fails($q$select public.leave_tournament('A2')$q$, 'too late'), 'no refund after the start');
  perform pg_temp.as_user('00000000-0000-0000-0000-000000000001');
  perform pg_temp.expect(pg_temp.fails($q$select public.join_tournament('A2')$q$, 'not open'), 'no entry after the start');
  perform pg_temp.as_user(h);
  perform pg_temp.expect(pg_temp.fails($q$select public.cancel_tournament('A2')$q$, 'before the start'), 'host cannot cancel after the start');
  perform pg_temp.expect(pg_temp.fails($q$select public.finish_tournament('A2', '[
    {"user_id": "00000000-0000-0000-0000-000000000001", "rank": 1, "points": 3},
    {"user_id": "00000000-0000-0000-0000-000000000002", "rank": 1, "points": 3}]')$q$, 'one player each'), 'no shared first place');
  -- The game server lost the table: the players get their fees back.
  k0 := pg_temp.bal(k); h0 := pg_temp.bal(h);
  perform public.finish_tournament('A2', '[]');
  perform pg_temp.expect(pg_temp.bal(k) = k0 + 5000 and pg_temp.bal(h) = h0 + 10000, 'lost table: everyone refunded');
  -- Nobody ever finished it.
  execute format(make, 'A3', '{100}');
  perform pg_temp.as_user(k); perform public.join_tournament('A3');
  update public.tournaments set starts_at = now() - interval '4 hours' where id = 'A3';
  k0 := pg_temp.bal(k);
  perform pg_temp.expect(public.refund_lost_tournaments() = 1, 'forgotten tournament found');
  perform pg_temp.expect(pg_temp.bal(k) = k0 + 5000, 'forgotten tournament refunded');
  perform pg_temp.expect(public.refund_lost_tournaments() = 0, 'only once');
end $$;

-- New prizes wait 24 hours; a paused account cannot take money out.
do $$
declare w text := '00000000-0000-0000-0000-000000000004'; pid uuid;
begin
  insert into public.payout_details (user_id, legal_name, provider, msisdn) values (w::uuid, 'Four Test', 'mtn', '256770000004');
  alter table public.payout_details disable trigger payout_details_touch;
  update public.payout_details set changed_at = now() - interval '3 days' where user_id = w::uuid;
  alter table public.payout_details enable trigger payout_details_touch;
  perform pg_temp.expect(pg_temp.fails(format('select public.request_withdrawal(%L, 2000, %L)', w, 'w1'), 'wait 24 hours'), 'fresh prize waits');
  update public.wallet_ledger set created_at = now() - interval '2 days' where user_id = w::uuid;
  insert into public.paused_accounts values (w::uuid, 'under review');
  perform pg_temp.expect(pg_temp.fails(format('select public.request_withdrawal(%L, 2000, %L)', w, 'w2'), 'paused'), 'paused account cannot withdraw');
  delete from public.paused_accounts;
  pid := public.request_withdrawal(w::uuid, 2000, 'w3');
  perform pg_temp.expect(pg_temp.bal(w) = 3000, 'after a day the prize can be taken out');
end $$;

-- A payment the network first called failed, and then paid, is credited.
do $$
declare pid uuid; b bigint := pg_temp.bal('00000000-0000-0000-0000-000000000002');
begin
  insert into public.payments (user_id, direction, provider, msisdn, amount)
  values ('00000000-0000-0000-0000-000000000002', 'in', 'mtn', '256770000002', 700) returning id into pid;
  perform public.fail_payment(pid, 'timeout');
  perform public.confirm_deposit(pid, 'late'); perform public.confirm_deposit(pid, 'late');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-000000000002') = b + 700, 'late payment credited once');
end $$;

-- The owner: free tournaments, paid by the platform's own account.
do $$
declare o text := '00000000-0000-0000-0000-000000000009'; e0 bigint;
begin
  insert into auth.users (id) values (o::uuid);
  insert into public.owner (user_id) values (o::uuid);
  perform pg_temp.as_user(o);
  perform pg_temp.expect(public.is_owner(), 'owner known');
  perform public.create_tournament('O1', 'Free Cup', 'english', 'arena', 3, 2,
    now() + interval '7 hours', 60, 5, 50, 0, 20000, '{60,40}', '{"mode": "single", "nameA": "Kiosk"}');
  perform pg_temp.expect(pg_temp.bal(o) = 0, 'the owner pays nothing');
  e0 := (select sum(amount) from public.wallet_ledger where user_id is null);
  perform public.finish_tournament('O1', '[
    {"user_id": "00000000-0000-0000-0000-000000000001", "rank": 1, "points": 3},
    {"user_id": "00000000-0000-0000-0000-000000000002", "rank": 2, "points": 0}]');
  perform pg_temp.expect((select sum(amount) from public.wallet_ledger where user_id is null) = e0, 'the platform paid the 20000 at creation');
  perform pg_temp.expect((public.owner_overview() ->> 'players')::int > 5, 'owner sees the overview');
  -- The overview must match the ledger: owed + earned = in - out.
  perform pg_temp.expect((select (v ->> 'owed')::bigint + (v ->> 'earned')::bigint
      = (v ->> 'deposits')::bigint - (v ->> 'withdrawals')::bigint
        - (select coalesce(sum(amount), 0) from public.payments where direction = 'out' and status = 'pending')
      from public.owner_overview() v), 'the books balance');
  perform pg_temp.as_user('00000000-0000-0000-0000-000000000001');
  perform pg_temp.expect(pg_temp.fails('select public.owner_overview()', 'owner only'), 'players cannot see owner pages');
  perform pg_temp.expect(pg_temp.fails('select public.owner_fair_play()', 'owner only'), 'nor fair play');
  perform pg_temp.expect(pg_temp.fails(format('select public.owner_pause(%L, %L)', o, 'xxx'), 'owner only'), 'nor pause anyone');
end $$;

-- The app cannot write money directly.
do $$
declare failed boolean := false;
begin
  set local role authenticated;
  perform set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000001', true);
  begin
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values ('00000000-0000-0000-0000-000000000001', 1000000, 'deposit', 'free money');
  exception when insufficient_privilege then failed := true;
  end;
  perform pg_temp.expect(failed, 'app cannot insert into the ledger');
  failed := false;
  begin
    perform public.confirm_deposit(gen_random_uuid(), 'x');
  exception when insufficient_privilege then failed := true;
  end;
  perform pg_temp.expect(failed, 'app cannot confirm deposits');
  failed := false;
  begin
    perform public.request_withdrawal(auth.uid(), 1000, 'direct');
  exception when insufficient_privilege then failed := true;
  end;
  perform pg_temp.expect(failed, 'app cannot start a withdrawal by itself');
  failed := false;
  begin
    insert into public.owner (user_id) values (auth.uid());
  exception when insufficient_privilege then failed := true;
  end;
  perform pg_temp.expect(failed, 'nobody can make themselves the owner');
  perform pg_temp.expect((select count(*) from public.payout_details) = 1,
    'owner sees own payout details');
  perform set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000002', true);
  perform pg_temp.expect((select count(*) from public.payout_details) = 0,
    'others cannot see payout details');
  perform pg_temp.expect((select bool_and(user_id = auth.uid()) from public.payments),
    'only own payments visible');
  reset role;
end $$;

-- Going live wipes the test money, once.
do $$
begin
  perform pg_temp.expect(pg_temp.fails('select public.go_live()', 'already live'), 'go live only once');
  update public.platform set money = 'test';
  perform public.go_live();
  perform pg_temp.expect(not exists (select 1 from public.wallet_ledger), 'no test money left');
end $$;

select 'ALL MONEY TESTS PASSED' as result;
