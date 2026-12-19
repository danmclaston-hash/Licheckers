-- Money tests. Each block raises an error if something is wrong.
\set ON_ERROR_STOP on
set client_min_messages = warning;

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
    perform public.request_withdrawal(5000, 'k1');
  exception when others then failed := true;
  end;
  perform pg_temp.expect(failed, 'no withdrawal without payout details');
  insert into public.payout_details (user_id, legal_name, provider, msisdn)
  values ('00000000-0000-0000-0000-000000000001', 'Amina Nakato', 'airtel', '256750000001');
  -- New details: withdrawals wait 48 hours (stops a thief who changes the number).
  failed := false;
  begin
    perform public.request_withdrawal(5000, 'k0');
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
    perform public.request_withdrawal(999999, 'k2');
  exception when others then failed := true;
  end;
  perform pg_temp.expect(failed, 'cannot withdraw more than the balance');
  pid := public.request_withdrawal(5000, 'k3');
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
    perform public.request_withdrawal(5000, 'k9');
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
-- (only 1 player finished in the table) goes back to the host.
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
    {"user_id": "00000000-0000-0000-0000-000000000004", "rank": 1, "points": 12}]');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-000000000004') = 5000,
    'winner gets 50% of the pool');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-00000000000a')
    = h0 + 5000 + 18500, 'host: unreached prizes back + entries minus 15% of profit');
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
      '{"mode": "single", "piecesA": true}');
  exception when others then failed := true;
  end;
  perform pg_temp.expect(failed, 'sponsored needs 6 hours');
  h0 := pg_temp.bal('00000000-0000-0000-0000-00000000000a');
  perform public.create_tournament('T3', 'Sponsored', 'english', 'arena', 3, 2,
    now() + interval '7 hours', 60, 5, 50, 0, 10000, '{100}',
    '{"mode": "single", "piecesA": true}');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-00000000000a')
    = h0 - 10000 - 3700 - 18000, 'theme 15000 + pieces 3000 charged');
  perform public.cancel_tournament('T3');
  perform pg_temp.expect(pg_temp.bal('00000000-0000-0000-0000-00000000000a')
    = h0 - 3700 - 18000, 'cancel returns the pool');
end $$;

-- Test money can never be withdrawn.
do $$
declare failed boolean := false; pid uuid;
begin
  insert into auth.users (id) values ('00000000-0000-0000-0000-000000000006');
  perform pg_temp.deposit('00000000-0000-0000-0000-000000000006', 9000, 'sandbox');
  insert into public.payout_details (user_id, legal_name, provider, msisdn)
  values ('00000000-0000-0000-0000-000000000006', 'Test Person', 'mtn', '256770000006');
  alter table public.payout_details disable trigger payout_details_touch;
  update public.payout_details set changed_at = now() - interval '3 days'
   where user_id = '00000000-0000-0000-0000-000000000006';
  alter table public.payout_details enable trigger payout_details_touch;
  perform pg_temp.as_user('00000000-0000-0000-0000-000000000006');
  begin
    pid := public.request_withdrawal(5000, 'k-test');
  exception when others then failed := sqlerrm like '%test money%';
  end;
  perform pg_temp.expect(failed, 'test money cannot be withdrawn');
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
  perform pg_temp.expect((select count(*) from public.payout_details) = 1,
    'owner sees own payout details');
  perform set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000002', true);
  perform pg_temp.expect((select count(*) from public.payout_details) = 0,
    'others cannot see payout details');
  perform pg_temp.expect((select count(*) from public.payments) = 1,
    'only own payments visible');
  reset role;
end $$;

select 'ALL MONEY TESTS PASSED' as result;
