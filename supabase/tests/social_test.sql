-- Friends, planned games, notifications, the leaderboard and sponsors.
\set ON_ERROR_STOP on
set client_min_messages = warning;
create function pg_temp.expect(ok boolean, what text) returns void
language plpgsql as $$ begin if ok is not true then raise exception 'FAILED: %', what; end if; end $$;
create function pg_temp.id(n int) returns uuid language sql as $$ select ('00000000-0000-0000-0000-0000000000f' || n)::uuid $$;
create function pg_temp.as_user(n int) returns void language sql as $$
  select set_config('request.jwt.claim.sub', pg_temp.id(n)::text, false)
$$;
create function pg_temp.says(cmd text) returns text language plpgsql as $$
begin execute cmd; return 'ok'; exception when others then return sqlerrm; end $$;
create function pg_temp.told(n int, k text) returns bigint language sql as $$
  select count(*) from public.notices where user_id = pg_temp.id(n) and kind = k
$$;
truncate public.notices, public.owner, public.sponsor_views;

insert into auth.users (id, email, raw_user_meta_data)
select pg_temp.id(n), 'f' || n || '@x.ug', jsonb_build_object('username', 'friend_' || n) from generate_series(1, 4) n;

-- ---- friends ----
select pg_temp.as_user(1);
select public.friend_ask(pg_temp.id(2));
select public.friend_ask(pg_temp.id(2));
select pg_temp.expect(pg_temp.told(2, 'friend_asked') = 1, 'asking twice tells them once');
select pg_temp.expect((select state from public.my_friends()) = 'asked_them', 'my request');
select pg_temp.expect(pg_temp.says('select public.friend_ask(auth.uid())') = 'no such player', 'not myself');
select public.friend_answer(pg_temp.id(2), true);
select pg_temp.expect((select state from public.my_friends()) = 'asked_them', 'I cannot answer my own request');
select pg_temp.expect(pg_temp.says($$select public.ask_match(pg_temp.id(2), 'english', 5, 3, true)$$) = 'only friends', 'games only with friends');
select pg_temp.as_user(3);
select public.friend_answer(pg_temp.id(1), true);
select pg_temp.expect((select count(*) from public.my_friends()) = 0, 'a stranger cannot answer');
select pg_temp.as_user(2);
select pg_temp.expect((select state from public.my_friends()) = 'asked_me', 'their request');
select public.friend_ask(pg_temp.id(1)); -- both ask: friends
select pg_temp.expect((select state from public.my_friends()) = 'friend', 'friends');
select pg_temp.expect(pg_temp.told(1, 'friend_accepted') = 1, 'told');

-- ---- a planned game ----
select pg_temp.as_user(1);
select pg_temp.expect(pg_temp.says($$select public.ask_match(pg_temp.id(2), 'english', 5, 3, true, now() - interval '1 day')$$) like 'choose a time%', 'not in the past');
select public.ask_match(pg_temp.id(2), 'english', 5, 3, true, now() + interval '2 hours') as m \gset
select pg_temp.expect(pg_temp.says(format('select public.answer_match(%L, true)', :'m')) = 'no such request', 'the asker cannot accept');
select pg_temp.as_user(2);
select public.answer_match(:'m', true);
select pg_temp.expect((select count(*) from public.notices where match_id = :'m' and kind in ('match_soon', 'match_now')) = 4, 'both are told, before and at the time');
select pg_temp.expect((select bool_and(m.starts_at - n.send_at = interval '10 minutes') from public.notices n join public.matches m on m.id = n.match_id where n.kind = 'match_soon'), '10 minutes before');
select pg_temp.expect((select username from public.my_matches()) = 'friend_1', 'on my list');
select public.cancel_match(:'m');
select pg_temp.expect((select count(*) from public.notices where match_id = :'m' and sent_at is null and kind in ('match_soon', 'match_now')) = 0, 'cancelled: no reminders');
select pg_temp.expect(pg_temp.told(1, 'match_cancelled') = 1, 'the other one is told');
select pg_temp.expect((select count(*) from public.my_matches()) = 0, 'off the list');

-- ---- play now, then stop being friends ----
select pg_temp.as_user(1);
select public.ask_match(pg_temp.id(2), 'english', 3, 2, true);
select public.ask_match(pg_temp.id(2), 'russian', 3, 2, true);
select pg_temp.expect((select count(*) from public.my_matches()) = 1, 'a new "play now" replaces the old one');
select public.player_block(pg_temp.id(2), true);
select pg_temp.expect((select count(*) from public.my_matches()) = 0, 'blocked: no games');
select pg_temp.as_user(2);
truncate public.notices;
select public.friend_ask(pg_temp.id(1));
select pg_temp.expect((select count(*) from public.my_friends()) = 0 and pg_temp.told(1, 'friend_asked') = 0, 'a blocked player cannot reach me');

-- ---- notifications ----
select pg_temp.as_user(3);
select pg_temp.expect(pg_temp.says($$select public.save_push_device('https://evil.example/x', repeat('a', 87), repeat('b', 22), 'en')$$) like '%push_devices%', 'only real push services');
select pg_temp.expect(pg_temp.says($$select public.save_push_device('https://fcm.googleapis.com.evil.com/x', repeat('a', 87), repeat('b', 22), 'en')$$) like '%push_devices%', 'no look-alikes');
select public.save_push_device('https://fcm.googleapis.com/fcm/send/abc', repeat('a', 87), repeat('b', 22), 'sw');
select pg_temp.as_user(1);
select public.friend_ask(pg_temp.id(3));
select pg_temp.expect(jsonb_array_length(public.claim_notices()) = 1, 'sent to the device');
select pg_temp.expect(jsonb_array_length(public.claim_notices()) = 0, 'only once');
do $$ declare failed boolean := false; begin
  set local role authenticated;
  begin perform public.claim_notices(); exception when insufficient_privilege then failed := true; end;
  perform pg_temp.expect(failed, 'the app cannot read the notifications of others');
  failed := false;
  begin perform 1 from public.push_keys; exception when insufficient_privilege then failed := true; end;
  perform pg_temp.expect(failed, 'nor the keys');
  failed := false;
  begin perform 1 from public.friend_links; exception when insufficient_privilege then failed := true; end;
  perform pg_temp.expect(failed, 'nor who is friends with whom');
end $$;

-- ---- leaderboard ----
insert into public.ratings (user_id, perf, rating, deviation, games) values
  (pg_temp.id(1), 'test/blitz', 1700, 60, 30), (pg_temp.id(2), 'test/blitz', 1700, 60, 40),
  (pg_temp.id(3), 'test/blitz', 1900, 60, 9), (pg_temp.id(4), 'test/blitz', 2400, 300, 1);
select pg_temp.expect((select array_agg(username order by place) from public.leaderboard('test/blitz'))
  = array['friend_3', 'friend_2', 'friend_1'], 'best first, no shared place, no unsettled rating');

-- ---- sponsors ----
insert into public.wallet_ledger (user_id, amount, kind, ref) values (pg_temp.id(1), 2000000, 'deposit', 'sponsor-test');
insert into public.owner (user_id) values (pg_temp.id(4));
create function pg_temp.sponsored(tid text, s jsonb) returns text language sql as $$
  select public.create_tournament(tid, 'Sponsor Cup', 'english', 'arena', 3, 2, now() + interval '7 hours',
    60, 5, 50, 0, 10000, '{100}', s)
$$;
select pg_temp.as_user(1);
select pg_temp.expect(pg_temp.says($q$select pg_temp.sponsored('s0', '{"mode":"single","nameA":"X","linkA":"javascript:alert(1)"}')$q$) = 'the sponsor is not complete', 'no dangerous links');
select pg_temp.expect(pg_temp.says($q$select pg_temp.sponsored('s0', '{"mode":"single","nameA":"X","logoA":"00000000-0000-0000-0000-0000000000f2/a.png"}')$q$) = 'the sponsor is not complete', 'not the picture of somebody else');
select pg_temp.sponsored('s1', '{"mode":"single","nameA":"Kiosk","colourA":"#aa2200","linkA":"https://kiosk.ug","logoA":"00000000-0000-0000-0000-0000000000f1/a1.png"}');
select public.set_tournament_voice('s1', false);
select pg_temp.as_user(2);
select public.set_tournament_voice('s1', true);
select pg_temp.as_user(1);
select pg_temp.expect((select not voice from public.tournaments where id = 's1'), 'only the host decides about voice');
select pg_temp.expect((select sponsor_state from public.tournaments where id = 's1') = 'waiting' and pg_temp.told(4, 'sponsor_waiting') = 1, 'waits, and the owner is told');
select pg_temp.expect(pg_temp.says('select public.owner_sponsor_answer(''s1'', true)') = 'owner only', 'a host cannot approve');
select pg_temp.as_user(2);
select public.sponsor_seen('s1', true);
select pg_temp.as_user(4);
select public.owner_sponsor_answer('s1', true);
select pg_temp.expect(pg_temp.told(1, 'sponsor_approved') = 1, 'the host is told');
select pg_temp.as_user(2);
select public.sponsor_seen('s1');
select public.sponsor_seen('s1', true);
select public.sponsor_seen('s1');
select pg_temp.expect(public.sponsor_report('s1') is null, 'the numbers are for the host');
select pg_temp.as_user(1);
select public.sponsor_seen('s1', true);
select pg_temp.expect(public.sponsor_report('s1') @> '{"seen": 1, "tapped": 1}', 'each player counts once, the host never');
-- Refused: the fee comes back, once.
select public.wallet_balance(auth.uid()) as before \gset
select pg_temp.sponsored('s2', '{"mode":"single","nameA":"Bad"}');
select pg_temp.as_user(4);
select pg_temp.expect(pg_temp.says('select public.owner_sponsor_answer(''s2'', false)') = 'say why', 'a no needs a reason');
select public.owner_sponsor_answer('s2', false, 'Not allowed here');
select pg_temp.as_user(1);
select pg_temp.expect(public.wallet_balance(auth.uid()) = :before - 10000 - (public.licheckers_fees() ->> 'creation')::bigint, 'only the pool and the creation fee are gone');
select pg_temp.sponsored('s3', '{"mode":"single","nameA":"Late"}');
select public.cancel_tournament('s3');
select pg_temp.expect((select count(*) from public.wallet_ledger where kind = 'sponsor_refund' and ref = 's3') = 2, 'never looked at: refunded');
select pg_temp.as_user(4);
select pg_temp.sponsored('s4', '{"mode":"single","nameA":"Our partner"}');
select pg_temp.expect((select sponsor_state from public.tournaments where id = 's4') = 'approved', 'the owner approves the own ones');
-- The prices: each brand for its strip and its pieces, the background once.
select pg_temp.expect(public.sponsor_fee(s::jsonb) = fee, s) from (values
  ('{"mode":"single"}', 120000), ('{"mode":"single","piecesA":true}', 160000),
  ('{"mode":"single","piecesA":true,"piecesB":true,"wall":"x"}', 180000),
  ('{"mode":"half"}', 240000), ('{"mode":"half","piecesA":true}', 280000),
  ('{"mode":"half","piecesA":true,"piecesB":true,"wall":"x"}', 340000),
  ('{"mode":"free"}', 0), ('{}', 0)) as t(s, fee);
select pg_temp.expect(public.sponsor_fee(null) = 0, 'no sponsor, no fee');
-- Nobody gets a part of the look without paying for it, and nothing unknown.
select pg_temp.expect(not coalesce(public._good_sponsor(s::jsonb, pg_temp.id(1)), false), s) from (values
  ('{"mode":"single","nameA":"X","wordsA":"MTN"}'), ('{"mode":"single","nameA":"X","pieceB":"#112233"}'),
  ('{"mode":"half","nameA":"X","nameB":"Y","piecesA":true,"wordsB":"Y"}'),
  ('{"mode":"single","nameA":"X","piecesA":true,"wordsA":"seventeen letters"}'),
  ('{"mode":"single","nameA":"X","piecesA":"yes"}'), ('{"mode":"single","nameA":"X","colourA":"red"}'),
  ('{"mode":"single","nameA":"X","wall":"https://evil.ug/x.png"}'), ('{"mode":"single","nameA":"X","html":"x"}'),
  ('{"mode":"single","nameA":{"a":1}}'), ('{"mode":"single"}')) as t(s);
select pg_temp.expect(public._good_sponsor('{"mode":"half","nameA":"X","nameB":"Y","piecesA":true,"piecesB":true,"wordsA":"","wordsB":"Y 2","stampA":"00000000-0000-0000-0000-0000000000f1/s.png","pieceA":"#ffcc00","pieceB":"#001122","board":"clear-green","wall":"00000000-0000-0000-0000-0000000000f1/w.png"}', pg_temp.id(1)), 'everything that was paid for');
-- The list shows an approved brand, and never one that waits.
select pg_temp.as_user(1);
select pg_temp.sponsored('s5', '{"mode":"single","nameA":"Waiting"}');
select pg_temp.expect(x -> 'brands' #>> '{a,name}' = 'Kiosk' and not x ? 'sponsor', 'approved: in the list')
  from jsonb_array_elements(public.tournament_list()) x where x ->> 'id' = 's1';
select pg_temp.expect(x -> 'brands' = 'null'::jsonb, 'waiting: not in the list')
  from jsonb_array_elements(public.tournament_list()) x where x ->> 'id' = 's5';
-- A new price never changes what goes back.
select public.wallet_balance(auth.uid()) as before \gset
begin;
create or replace function public.licheckers_fees() returns jsonb language sql immutable as $$
  select '{"creation":3700,"cut_percent":15,"theme":999000,"pieces":1,"wall":1}'::jsonb $$;
select public.cancel_tournament('s5');
select pg_temp.expect(public.wallet_balance(auth.uid()) = :before + 10000 + 120000, 'the price of that day comes back');
rollback;

-- ---- the game server calls a player to an invite link; players cannot ----
reset role;
set role service_role;
insert into public.notices (user_id, kind, data) values (pg_temp.id(2), 'invite_here', '{"name":"kato","code":"abcd2345"}');
reset role;
select pg_temp.expect(exists (select 1 from public.notices where kind = 'invite_here'), 'the server may call');
select pg_temp.expect(not has_table_privilege('authenticated', 'public.notices', 'insert'), 'a player may not');

-- ---- an erased account with money history keeps no friends ----
select public._erase_account(pg_temp.id(1));
select pg_temp.expect(not exists (select 1 from public.friend_links where pg_temp.id(1) in (a, b)), 'friends erased');
select '
 ALL SOCIAL TESTS PASSED' as " ";
