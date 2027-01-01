-- A thief has a stolen sign-in of a player, and goes around the app.
\set QUIET on
set client_min_messages = warning;
create function pg_temp.expect(ok boolean, what text) returns void language plpgsql as $$
begin if ok is not true then raise exception 'FAILED: %', what; end if; end $$;
-- What the database answers: null = it was done.
create function pg_temp.says(cmd text) returns text language plpgsql as $$
begin execute cmd; return null; exception when others then return sqlerrm; end $$;
create function pg_temp.id(n int) returns uuid language sql immutable as $$
  select ('00000000-0000-0000-0000-0000000005' || lpad(n::text, 2, '0'))::uuid $$;
create function pg_temp.as_user(n int, session uuid default null) returns void language sql as $$
  select set_config('request.jwt.claim.sub', pg_temp.id(n)::text, false),
         set_config('request.jwt.claim.session_id', coalesce(session, pg_temp.id(n))::text, false) $$;
grant execute on all functions in schema pg_temp to public;
truncate public.owner;

insert into auth.users (id, email, encrypted_password) values
  (pg_temp.id(1), 'amina@gmail.com', '$2a$old'), (pg_temp.id(2), 'kato@gmail.com', null),
  (pg_temp.id(3), 'owner@gmail.com', null);
insert into public.owner (user_id) values (pg_temp.id(3));
-- Everybody signed in yesterday.
update auth.sessions set created_at = now() - interval '25 hours' where user_id in (pg_temp.id(1), pg_temp.id(2), pg_temp.id(3));

-- ---- through the sign-in service ----
set session authorization supabase_auth_admin;
select pg_temp.expect(pg_temp.says($q$insert into auth.users (id, email, encrypted_password) values (pg_temp.id(4), 'victim@gmail.com', '$2a$x')$q$)
  = 'new accounts start with Google', 'nobody waits inside the address of another person');
select pg_temp.expect(pg_temp.says($q$insert into auth.users (id, email) values (pg_temp.id(4), 'new@gmail.com')$q$) is null, 'Google makes accounts');
select pg_temp.expect(pg_temp.says($q$update auth.users set encrypted_password = '$2a$thief' where id = pg_temp.id(1)$q$) = 'prove it is you', 'no new password with an old sign-in');
select pg_temp.expect(pg_temp.says($q$update auth.users set encrypted_password = '$2a$thief' where id = pg_temp.id(2)$q$) = 'prove it is you', 'no first password either');
select pg_temp.expect(pg_temp.says($q$update auth.users set email = 'thief@x.ug' where id = pg_temp.id(1)$q$) like 'an email address%', 'the address stays');
select pg_temp.expect(pg_temp.says($q$update auth.users set email_change = 'thief@x.ug' where id = pg_temp.id(1)$q$) like 'an email address%', 'not even a request for it');
select pg_temp.expect(pg_temp.says($q$update auth.users set raw_user_meta_data = '{"a":1}', email_change = '' where id = pg_temp.id(1)$q$) is null, 'normal updates go on');
-- The player types the old password: the service makes a new session.
insert into auth.sessions (id, user_id, user_agent) values ('00000000-0000-0000-0000-0000000005aa', pg_temp.id(1), 'Dart/3.14 (dart:io)');
select pg_temp.expect(pg_temp.says($q$update auth.users set encrypted_password = '$2a$new' where id = pg_temp.id(1)$q$) is null, 'the real player can');
reset session authorization;
select pg_temp.expect((select count(*) from public.security_events where user_id = pg_temp.id(1) and kind = 'password_changed') = 1
  and (select count(*) from public.notices where user_id = pg_temp.id(1) and kind = 'password_changed') = 1, 'and is told');
select pg_temp.expect(pg_temp.says($q$update auth.users set encrypted_password = '$2a$repair', email = 'kato2@gmail.com' where id = pg_temp.id(2)$q$) is null, 'the owner of the project can repair an account');

-- ---- the number for the prizes ----
create function pg_temp.pay(n int, number text) returns text language sql as $$
  select pg_temp.says(format($q$insert into public.payout_details (user_id, legal_name, provider, msisdn)
    values (%L, 'Kato Kato', 'airtel', %L) on conflict (user_id) do update set msisdn = excluded.msisdn$q$, pg_temp.id(n), number)) $$;
select pg_temp.as_user(2);
set role authenticated;
select pg_temp.expect(pg_temp.pay(2, '256750000009') = 'prove it is you', 'no prize number with an old sign-in: ' || coalesce(pg_temp.pay(2, '256750000009'), 'done'));
reset role;
insert into auth.sessions (id, user_id, created_at) values ('00000000-0000-0000-0000-0000000005bb', pg_temp.id(2), now() - interval '14 minutes');
select pg_temp.expect(pg_temp.pay(2, '256750000009') = 'prove it is you', 'the new session of somebody else does not help the old one');
select pg_temp.as_user(2, '00000000-0000-0000-0000-0000000005bb');
set role authenticated;
select pg_temp.expect(pg_temp.pay(2, '256750000001') is null, 'the real player can');
select pg_temp.expect(pg_temp.says('update public.payout_details set updated_at = now()') is null, 'the same number: nothing to prove');
reset role;
select pg_temp.expect((select count(*) from public.security_events where kind = 'payout_changed' and user_id = pg_temp.id(2)) = 1, 'told once');
-- A session of another player in a forged request counts for nothing.
select pg_temp.as_user(1, '00000000-0000-0000-0000-0000000005bb');
select pg_temp.expect(public._proved_at() is null, 'a session belongs to one player');

-- ---- the owner, and no lock without a key ----
select pg_temp.as_user(3);
select pg_temp.expect(pg_temp.says('select public.owner_overview()') = 'prove it is you', 'once a day the owner signs in again');
update public.owner set ask_again = null;
select pg_temp.expect(pg_temp.says('select public.owner_overview()') is null, 'way in 2: switched off in the SQL editor');
update public.owner set ask_again = '24 hours';
insert into auth.sessions (id, user_id) values ('00000000-0000-0000-0000-0000000005cc', pg_temp.id(3));
select pg_temp.as_user(3, '00000000-0000-0000-0000-0000000005cc');
select pg_temp.expect(pg_temp.says('select public.owner_overview()') is null, 'way in 1: Google');
select pg_temp.as_user(3, '00000000-0000-0000-0000-0000000099ff');
select pg_temp.expect(pg_temp.says('select public.owner_overview()') = 'prove it is you', 'a session that was signed out');
select pg_temp.expect(public.is_owner(), 'the free tournaments of the owner do not ask');
select pg_temp.as_user(1);
select pg_temp.expect(pg_temp.says('select public.owner_overview()') = 'owner only', 'players stay outside');

-- ---- my devices ----
select pg_temp.as_user(1, '00000000-0000-0000-0000-0000000005aa');
set role authenticated;
select pg_temp.expect(s ->> 'password' = 'true' and s ->> 'fresh' = 'true' and jsonb_array_length(s -> 'devices') = 2
  and s #>> '{devices,0,here}' = 'true' and s #>> '{devices,1,here}' = 'false' and s #>> '{events,0,kind}' = 'password_changed', s::text)
  from public.my_security() s;
select public.sign_out_device('00000000-0000-0000-0000-0000000005bb');
select public.sign_out_device(pg_temp.id(1));
select pg_temp.expect(jsonb_array_length(public.my_security() -> 'devices') = 1, 'the old device is out');
select pg_temp.expect(pg_temp.says('select * from public.security_events') like 'permission denied%', 'the table itself is closed');
select pg_temp.expect(pg_temp.says('select public._security_event(auth.uid(), ''password_changed'')') like 'permission denied%', 'no false alarms');
reset role;
select pg_temp.expect(exists (select 1 from auth.sessions where id = '00000000-0000-0000-0000-0000000005bb'), 'nobody signs out somebody else');
set role anon;
select pg_temp.expect(pg_temp.says('select public.my_security()') like 'permission denied%', 'only for players');
reset role;
\echo '  ALL SECURITY TESTS PASSED'
