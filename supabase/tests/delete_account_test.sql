-- Deleting an account: the 10-day wait, what blocks it, and what is erased.
\set ON_ERROR_STOP on
set client_min_messages = warning;

create function pg_temp.expect(ok boolean, what text) returns void
language plpgsql as $$ begin if ok is not true then raise exception 'FAILED: %', what; end if; end $$;
create function pg_temp.as_user(u text) returns void language sql as $$
  select set_config('request.jwt.claim.sub', u, false)
$$;
create function pg_temp.refused() returns text language plpgsql as $$
begin
  perform public.request_account_deletion();
  return null;
exception when others then return sqlerrm;
end $$;
create function pg_temp.move(u uuid, amount bigint, what text) returns void language sql as $$
  insert into public.wallet_ledger (user_id, amount, kind, ref)
  values (u, amount, case when amount > 0 then 'deposit' else 'withdrawal' end, what)
$$;

insert into auth.users (id, email, encrypted_password, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000d1', 'free@x.ug', 'h', '{"username": "never_paid"}'),
  ('00000000-0000-0000-0000-0000000000d2', 'paid@x.ug', 'h', '{"username": "has_paid"}'),
  ('00000000-0000-0000-0000-0000000000d3', 'back@x.ug', 'h', '{"username": "came_back"}');
insert into auth.identities (user_id) values ('00000000-0000-0000-0000-0000000000d2');
insert into auth.sessions (user_id) values ('00000000-0000-0000-0000-0000000000d2');
insert into public.payout_details (user_id, legal_name, provider, msisdn)
values ('00000000-0000-0000-0000-0000000000d2', 'Paid Person', 'airtel', '256750000002');
insert into public.games (id, variant, white_id, black_id, white_name, black_name,
  base_min, inc_sec, rated, result, reason, pdn)
values ('gdel', 'english', '00000000-0000-0000-0000-0000000000d1',
  '00000000-0000-0000-0000-0000000000d2', 'never_paid', 'has_paid', 3, 2, false,
  'draw', 'agreed', '');

-- Money in the wallet, or a payment on its way, blocks it.
select pg_temp.as_user('00000000-0000-0000-0000-0000000000d2');
select pg_temp.move('00000000-0000-0000-0000-0000000000d2', 5000, 'd-in');
select pg_temp.expect(pg_temp.refused() = 'withdraw your money first', 'money blocks deletion');
select pg_temp.move('00000000-0000-0000-0000-0000000000d2', -4500, 'd-out');
insert into public.payments (id, user_id, direction, provider, msisdn, amount)
values ('00000000-0000-0000-0000-0000000000ff', '00000000-0000-0000-0000-0000000000d2',
  'out', 'airtel', '256750000002', 4500);
select pg_temp.expect(pg_temp.refused() = 'a payment is still in progress', 'pending payment blocks');
update public.payments set status = 'success' where id = '00000000-0000-0000-0000-0000000000ff';

-- Hosting a tournament that has not finished blocks it.
insert into public.tournaments (id, host_id, name, variant, format, base_min, inc_sec,
  starts_at, duration_min) values ('tdel', '00000000-0000-0000-0000-0000000000d2', 'Open cup',
  'english', 'arena', 3, 2, now() + interval '1 day', 60);
select pg_temp.expect(pg_temp.refused() like 'finish or cancel%', 'hosting blocks');
update public.tournaments set status = 'cancelled' where id = 'tdel';
select pg_temp.expect(pg_temp.refused() is null, 'allowed once settled');

-- Asking again keeps the first date; others cannot see it.
do $$
declare a timestamptz; b timestamptz;
begin
  update public.account_deletions set delete_after = now() + interval '3 days'
   where user_id = '00000000-0000-0000-0000-0000000000d2';
  select delete_after into a from public.account_deletions
   where user_id = '00000000-0000-0000-0000-0000000000d2';
  b := public.request_account_deletion();
  perform pg_temp.expect(a = b, 'asking twice keeps the date');
end $$;
select pg_temp.as_user('00000000-0000-0000-0000-0000000000d1');
select pg_temp.expect(pg_temp.refused() is null, 'a free account can go');
select pg_temp.as_user('00000000-0000-0000-0000-0000000000d3');
select pg_temp.expect(pg_temp.refused() is null, 'third account asks');
do $$
declare failed boolean := false;
begin
  set local role authenticated;
  perform pg_temp.expect((select count(*) = 1 from public.account_deletions), 'only own request visible');
  begin perform public.erase_due_accounts();
  exception when insufficient_privilege then failed := true; end;
  perform pg_temp.expect(failed, 'the app cannot run the eraser');
  failed := false;
  begin delete from public.account_deletions;
  exception when insufficient_privilege then failed := true; end;
  perform pg_temp.expect(failed, 'the app cannot edit requests directly');
  reset role;
end $$;

-- Settings and progress: only your own, only the known kinds, never huge.
insert into public.player_data (user_id, key, value)
  values ('00000000-0000-0000-0000-0000000000d2', 'settings', '{"sound": true}');
do $$
declare failed boolean := false;
begin
  perform set_config('request.jwt.claim.sub', (select id::text from public.profiles where username = 'came_back'), true);
  set local role authenticated;
  perform pg_temp.expect((select count(*) = 0 from public.player_data), 'settings of others are hidden');
  insert into public.player_data (key, value) values ('lessons', '["a"]');
  insert into public.player_data (key, value) values ('lessons', '["a","b"]')
    on conflict (user_id, key) do update set value = excluded.value;
  perform pg_temp.expect((select value = '["a","b"]' from public.player_data), 'own progress saved');
  begin insert into public.player_data (user_id, key, value)
    values ('00000000-0000-0000-0000-0000000000d2', 'lessons', '[]');
  exception when insufficient_privilege then failed := true; end;
  perform pg_temp.expect(failed, 'cannot write for others');
  failed := false;
  begin insert into public.player_data (key, value) values ('settings', to_jsonb(repeat('x', 70000)));
  exception when check_violation then failed := true; end;
  perform pg_temp.expect(failed, 'huge values refused');
  failed := false;
  begin insert into public.player_data (key, value) values ('money', '1');
  exception when check_violation then failed := true; end;
  perform pg_temp.expect(failed, 'unknown kinds refused');
  reset role;
end $$;

-- Before the date nothing is erased; coming back cancels it.
select pg_temp.expect(public.erase_due_accounts() = 0, 'nothing erased before 10 days');
select public.cancel_account_deletion();
update public.account_deletions set delete_after = now() - interval '1 hour';
select pg_temp.expect(public.erase_due_accounts() = 2, 'both due accounts erased');
select pg_temp.expect((select count(*) = 1 from public.profiles where username = 'came_back'),
  'the one who came back is untouched');

-- Never moved money: gone completely.
select pg_temp.expect(not exists (select 1 from auth.users where email = 'free@x.ug'), 'free account removed');
-- Moved money: books kept, person erased.
select pg_temp.expect((select username::text like 'deleted_%' from public.profiles
  where id = '00000000-0000-0000-0000-0000000000d2'), 'name erased');
select pg_temp.expect((select email like 'deleted_%' and encrypted_password = '' and banned_until > now() + interval '50 years'
  from auth.users where id = '00000000-0000-0000-0000-0000000000d2'), 'sign-in erased and locked');
select pg_temp.expect(not exists (select 1 from public.payout_details
  where user_id = '00000000-0000-0000-0000-0000000000d2'), 'payout details erased');
select pg_temp.expect(not exists (select 1 from auth.identities
  where user_id = '00000000-0000-0000-0000-0000000000d2'), 'Google link erased');
select pg_temp.expect(not exists (select 1 from public.player_data
  where user_id = '00000000-0000-0000-0000-0000000000d2'), 'settings and progress erased');
select pg_temp.expect((select count(*) = 2 from public.wallet_ledger
  where user_id = '00000000-0000-0000-0000-0000000000d2'), 'money records kept');
select pg_temp.expect((select white_name = 'deleted' and black_name = 'deleted'
  from public.games where id = 'gdel'), 'names gone from old games');

-- An email waits for each step (sent once the email service is connected).
select pg_temp.expect((select count(*) = 1 from public.email_outbox
  where kind = 'account_deleted' and to_email = 'free@x.ug'), 'goodbye email waits');
select pg_temp.expect((select count(*) = 1 from public.email_outbox
  where kind = 'deletion_cancelled' and to_email = 'back@x.ug'), 'stay email waits');
select pg_temp.expect((select bool_and((data ->> 'on')::timestamptz
    between created_at + interval '9 days' and created_at + interval '11 days')
  from public.email_outbox where kind = 'deletion_requested' and to_email = 'back@x.ug'), 'the date is in 10 days');
update public.email_outbox set created_at = now() - interval '31 days';
select public.erase_due_accounts();
select pg_temp.expect(not exists (select 1 from public.email_outbox), 'old addresses are not kept');

select 'ALL ACCOUNT DELETION TESTS PASSED' as result;
