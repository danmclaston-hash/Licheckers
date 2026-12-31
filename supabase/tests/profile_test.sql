-- Profile pictures, public pages, reports about them, switching off.
\set ON_ERROR_STOP on
set client_min_messages = warning;
create function pg_temp.expect(ok boolean, what text) returns void
language plpgsql as $$ begin if ok is not true then raise exception 'FAILED: %', what; end if; end $$;
create function pg_temp.id(n int) returns uuid language sql as $$ select ('00000000-0000-0000-0000-00000abc000' || n)::uuid $$;
create function pg_temp.as_user(n int) returns void language sql as $$
  select set_config('request.jwt.claim.sub', pg_temp.id(n)::text, false)
$$;
create function pg_temp.says(cmd text) returns text language plpgsql as $$
begin execute cmd; return 'ok'; exception when others then return sqlerrm; end $$;
create function pg_temp.pic(n int, k int) returns text language sql as $$
  select pg_temp.id(n) || '/' || lpad(k::text, 20, 'a') || '.jpg'
$$;
-- An upload, as the storage service does it: with the rules of the player.
create function pg_temp.upload(n int, k int, folder int default null) returns text language plpgsql as $$
declare path text := pg_temp.pic(coalesce(folder, n), k);
begin
  perform pg_temp.as_user(n);
  execute 'set local role authenticated';
  begin
    insert into storage.objects (bucket_id, name, owner_id) values ('avatars', path, pg_temp.id(n)::text);
  exception when others then execute 'reset role'; return 'no'; end;
  execute 'reset role';
  return path;
end $$;
truncate public.owner, public.file_trash;
insert into auth.users (id, email, raw_user_meta_data)
select pg_temp.id(n), 'pic' || n || '@x.ug', jsonb_build_object('username', 'pic_' || n) from generate_series(1, 4) n;
insert into public.owner (user_id) values (pg_temp.id(4));

-- ---- pictures ----
select pg_temp.expect(pg_temp.upload(1, 1) <> 'no', 'my own folder');
select pg_temp.expect(pg_temp.upload(1, 2, 2) = 'no', 'not the folder of somebody else');
select pg_temp.as_user(1);
select pg_temp.expect(pg_temp.says('select public.set_picture(' || quote_literal(pg_temp.pic(1, 9)) || ')') = 'no such picture', 'only a real file');
select public.set_picture(pg_temp.pic(1, 1));
select pg_temp.expect((select avatar from public.profiles where id = pg_temp.id(1)) = pg_temp.pic(1, 1), 'picture set');
select pg_temp.expect((select count(*) from public.file_trash) = 0, 'the one in use stays');
select pg_temp.upload(1, 3);
select public.set_picture(pg_temp.pic(1, 3));
select pg_temp.expect((select array_agg(path) from public.file_trash) = array[pg_temp.pic(1, 1)], 'the old file goes');
select pg_temp.expect(pg_temp.says('select public.set_picture(' || quote_literal(pg_temp.pic(1, 1)) || ')') = 'no such picture', 'not one that waits for deletion');
select pg_temp.as_user(2);
select pg_temp.expect(pg_temp.says('select public.set_picture(' || quote_literal(pg_temp.pic(1, 3)) || ')') = 'no such picture', 'not a picture of somebody else');
select pg_temp.upload(3, k) from generate_series(1, 25) k;
select pg_temp.expect((select count(*) from storage.objects where owner_id = pg_temp.id(3)::text) = 20, 'at most 20 files at a time');
select pg_temp.expect(not has_table_privilege('authenticated', 'public.profiles', 'update'), 'no other way to set it');

-- ---- the public page ----
insert into public.games (id, variant, white_id, black_id, white_name, black_name, base_min, inc_sec, rated, result, reason, pdn)
select 'pg' || i, 'russian', pg_temp.id(1 + i % 2), pg_temp.id(2 - i % 2), 'a', 'b', 3, 2, true,
       (array['whiteWins', 'whiteWins', 'blackWins', 'draw'])[i], 'x', '' from generate_series(1, 4) i;
insert into public.ratings (user_id, perf, rating, deviation, games) values
  (pg_temp.id(1), 'russian/blitz', 1612.4, 80, 4), (pg_temp.id(2), 'russian/blitz', 1500, 80, 4);
select pg_temp.expect(public.player_card(pg_temp.id(1)) @> '{"name":"pic_1","won":2,"drawn":1,"lost":1,"ratings":{"russian/blitz":[1612,false,4]}}', 'numbers of player 1: ' || public.player_card(pg_temp.id(1))::text);
select pg_temp.expect(public.player_card(pg_temp.id(2)) @> '{"won":1,"drawn":1,"lost":2}', 'and the mirror of them');
select pg_temp.expect(not (public.player_card(pg_temp.id(1)) ? 'email'), 'nothing private');
select pg_temp.expect((select avatar from public.find_players('pic_1')) = pg_temp.pic(1, 3), 'search shows the picture');
select pg_temp.expect((select avatar from public.leaderboard('russian/blitz') where username = 'pic_1') = pg_temp.pic(1, 3), 'so does the leaderboard');

-- ---- reports ----
select pg_temp.expect(pg_temp.says('select public.report_profile(auth.uid(), ''picture'')') = 'no such player', 'not myself');
select pg_temp.expect(pg_temp.says('select public.report_profile(pg_temp.id(1), ''cheating'')') = 'no such player', 'only name and picture');
select public.report_profile(pg_temp.id(1), 'picture'), public.report_profile(pg_temp.id(1), 'picture'), public.report_profile(pg_temp.id(1), 'name');
select pg_temp.expect(pg_temp.says('select public.owner_pictures()') = 'owner only', 'owner page is closed');
select pg_temp.expect(pg_temp.says('select public.owner_picture_answer(pg_temp.id(1), true)') = 'owner only', 'and so is removing');
select pg_temp.as_user(4);
select pg_temp.expect(public.owner_pictures() -> 0 @> '{"username":"pic_1","pictures":1,"names":1}', 'reported first, counted once');
select public.owner_picture_answer(pg_temp.id(1), true);
select pg_temp.expect((select avatar is null from public.profiles where id = pg_temp.id(1)), 'removed');
select pg_temp.expect((select count(*) from public.file_trash) = 2, 'and the file goes');
select pg_temp.expect((select array_agg(reason) from public.reports where about = pg_temp.id(1) and closed_at is null) = array['name'], 'the report about the name is still open');
select public.owner_picture_answer(pg_temp.id(1), false);
select pg_temp.expect(not exists (select 1 from public.reports where about = pg_temp.id(1) and closed_at is null), 'name is fine: closed');
select pg_temp.upload(1, 4);
select pg_temp.expect(pg_temp.says('select public.set_picture(' || quote_literal(pg_temp.pic(1, 4)) || ')') = 'no new picture for 30 days', 'a pause after a bad picture');

-- ---- switching off ----
select pg_temp.as_user(1);
select public.friend_ask(pg_temp.id(2));
select pg_temp.as_user(2);
select public.friend_answer(pg_temp.id(1), true);
select public.ask_match(pg_temp.id(1), 'russian', 5, 3, true, now() + interval '2 days') as mid \gset
select pg_temp.as_user(1);
select public.answer_match(:'mid', true);
select public.save_push_device('https://fcm.googleapis.com/e1', repeat('a', 87), repeat('b', 22), 'en');
insert into public.tournaments (id, name, variant, format, base_min, inc_sec, starts_at, duration_min, host_id, status)
select 'pt1', 'My cup', 'russian', 'arena', 3, 2, now() + interval '1 day', 60, pg_temp.id(1), 'scheduled';
select pg_temp.expect(pg_temp.says('select public.deactivate_account()') = 'finish or cancel your tournaments first', 'not while people wait for my tournament');
select pg_temp.expect(public._deletion_blocker(pg_temp.id(1)) = 'finish or cancel your tournaments first', 'deleting still says the same');
update public.tournaments set status = 'cancelled' where id = 'pt1';
select public.deactivate_account(), public.deactivate_account();
select pg_temp.expect(public.player_card(pg_temp.id(1)) ->> 'name' = 'pic_1', 'I still see myself');
select pg_temp.expect((select status from public.matches where id = :'mid') = 'cancelled', 'planned games are off');
select pg_temp.expect((select count(*) from public.notices where user_id = pg_temp.id(2) and kind = 'match_cancelled') = 1, 'my friend is told, once');
select pg_temp.expect(not exists (select 1 from public.notices where match_id = :'mid' and sent_at is null and kind in ('match_soon', 'match_now')), 'no reminder for it');
select pg_temp.expect(not exists (select 1 from public.push_devices where user_id = pg_temp.id(1)), 'no messages to me');
select pg_temp.as_user(2);
select pg_temp.expect(public.player_card(pg_temp.id(1)) is null, 'no page');
select pg_temp.expect(not exists (select 1 from public.find_players('pic_1')), 'not found');
select pg_temp.expect(not exists (select 1 from public.my_friends()), 'not among friends');
select pg_temp.expect(not exists (select 1 from public.leaderboard('russian/blitz') where username = 'pic_1'), 'not on the leaderboard');
set role authenticated;
select pg_temp.expect(not exists (select 1 from public.profiles where username = 'pic_1'), 'nor in the table itself');
reset role;
select pg_temp.as_user(3);
select pg_temp.expect(pg_temp.says('select public.friend_ask(pg_temp.id(1))') = 'no such player', 'nobody can ask');
select pg_temp.as_user(1);
select public.reactivate_account();
select pg_temp.as_user(2);
select pg_temp.expect((select state from public.my_friends()) = 'friend', 'back, with all friends');
select pg_temp.expect((public.player_card(pg_temp.id(1)) ->> 'won')::int = 2, 'and all games');

select pg_temp.expect(public._deletion_blocker(pg_temp.id(4)) = 'the owner cannot be deleted', 'the owner stays');

-- ---- erased: no picture is left ----
truncate public.file_trash;
select public._erase_account(pg_temp.id(3));
select pg_temp.expect((select count(*) from public.file_trash) = 20, 'all files of an erased player go');
truncate public.file_trash;
select public._erase_account(pg_temp.id(1));
select pg_temp.expect((select avatar is null and deactivated_at is null from public.profiles where id = pg_temp.id(1)) and exists (select 1 from public.file_trash), 'also when the money history stays');
select '
 ALL PROFILE TESTS PASSED' as " ";
