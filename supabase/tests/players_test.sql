-- Unique names, finding players, reports and the fair play hints.
\set ON_ERROR_STOP on
set client_min_messages = warning;
create function pg_temp.expect(ok boolean, what text) returns void
language plpgsql as $$ begin if ok is not true then raise exception 'FAILED: %', what; end if; end $$;
create function pg_temp.as_user(n int) returns void language sql as $$
  select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-0000000000e' || n, false)
$$;
create function pg_temp.says(cmd text) returns text language plpgsql as $$
begin execute cmd; return 'ok'; exception when others then return sqlerrm; end $$;

insert into auth.users (id, email, raw_user_meta_data) values
  ('00000000-0000-0000-0000-0000000000e1', 'e1@x.ug', '{"username": "Nakato_1"}'),
  ('00000000-0000-0000-0000-0000000000e2', 'e2@x.ug', '{"username": "nakato_1"}'),
  ('00000000-0000-0000-0000-0000000000e3', 'e3@x.ug', '{"name": "Real Name From Google"}'),
  ('00000000-0000-0000-0000-0000000000e4', 'e4@x.ug', '{"username": "licheckers_admin"}');
select pg_temp.expect((select name_chosen and username = 'Nakato_1' from public.profiles where id::text like '%e1'), 'name kept');
select pg_temp.expect((select bool_and(not name_chosen and username::text like 'player\_%')
  from public.profiles where id::text similar to '%(e2|e3|e4)'), 'taken, missing and reserved names must be chosen again');

select pg_temp.as_user(3);
select pg_temp.expect(public.name_problem('NAKATO_1') = 'name taken', 'capital letters make no difference');
select pg_temp.expect(public.name_problem('ab') = 'name rule' and public.name_problem('a b c') = 'name rule', 'the rule');
select pg_temp.expect(public.name_problem('Admin99') = 'name reserved', 'reserved');
select pg_temp.expect(public.name_problem('okello') is null, 'free name');
select public.set_username('okello');
select pg_temp.expect((select name_chosen and username = 'okello' from public.profiles where id = auth.uid()), 'chosen');
select public.set_username('okello2');
select pg_temp.expect(pg_temp.says('select public.set_username(''okello3'')') like 'one new name%', 'not every day');
select pg_temp.as_user(2);
select pg_temp.expect(public.name_problem('Okello') = 'name taken', 'an old name cannot be taken over at once');

-- The app cannot write names directly, and cannot list everybody.
do $$
declare failed boolean := false;
begin
  set local role authenticated;
  begin update public.profiles set username = 'sneaky' where id = auth.uid();
  exception when insufficient_privilege then failed := true; end;
  perform pg_temp.expect(failed, 'names only through set_username');
  perform pg_temp.expect((select array_agg(username) = array['Nakato_1'] from public.find_players('nak')), 'found by the start of the name');
  perform pg_temp.expect((select count(*) = 0 from public.find_players('na')), 'at least 3 letters');
  perform pg_temp.expect((select count(*) = 0 from public.find_players('%%%')), 'no wildcards');
  reset role;
end $$;

-- 20 rated games: e1 beats e2 every time, thinking 3 seconds on each move.
insert into public.games (id, variant, white_id, black_id, white_name, black_name, base_min, inc_sec,
  rated, result, reason, pdn, white_times, black_times)
select 'fp' || i, 'english', '00000000-0000-0000-0000-0000000000e1', '00000000-0000-0000-0000-0000000000e2',
  'a', 'b', 3, 2, true, 'whiteWins', 'resign', '',
  (select array_agg(30 + (n % 2)) from generate_series(1, 25) n),
  (select array_agg(5 + (n * n * 7) % 90) from generate_series(1, 25) n)
  from generate_series(1, 20) i;

select pg_temp.as_user(2);
select public.report_player('fp1', 'cheating');
select public.report_player('fp1', 'cheating');
select pg_temp.expect((select count(*) = 1 from public.reports), 'one report per game');
select pg_temp.as_user(3);
select pg_temp.expect(pg_temp.says('select public.report_player(''fp1'', ''cheating'')') = 'no such game', 'only your own games');

select set_config('request.jwt.claim.sub', (select user_id::text from public.owner), false);
do $$
declare a jsonb; b jsonb;
begin
  select x into a from jsonb_array_elements(public.owner_fair_play()) x where x ->> 'username' = 'Nakato_1';
  select x into b from jsonb_array_elements(public.owner_fair_play()) x where x ->> 'id' like '%e2';
  perform pg_temp.expect(a -> 'flags' = '["steady", "winrate", "pair", "reported"]', 'the cheat is flagged: ' || coalesce(a ->> 'flags', 'none'));
  perform pg_temp.expect(b -> 'flags' = '["pair"]', 'the loser only for playing one person: ' || coalesce(b ->> 'flags', 'none'));
  perform pg_temp.expect(jsonb_array_length(a -> 'games_list') = 5, 'last games to check');
end $$;
select public.owner_pause('00000000-0000-0000-0000-0000000000e1', 'looks like an engine');
select pg_temp.expect(pg_temp.says(format('select public.owner_pause(%L, %L)', auth.uid(), 'oops')) = 'you cannot pause yourself', 'not yourself');
select public.owner_clear('00000000-0000-0000-0000-0000000000e1');
select pg_temp.expect(not exists (select 1 from public.paused_accounts)
  and not exists (select 1 from public.reports where closed_at is null), 'cleared');
select pg_temp.expect((select count(*) = 2 from public.owner_log), 'every action is written down');

-- Signed-out visitors can call none of it.
do $$
declare f text; bad text := '';
begin
  foreach f in array array['is_owner()', 'owner_overview()', 'owner_payments()', 'owner_fair_play()',
    'find_players(text)', 'set_username(text)', 'report_player(text, text)', 'my_withdrawable()',
    'go_live()', 'refund_lost_tournaments()', 'request_withdrawal(uuid, bigint, text)'] loop
    if has_function_privilege('anon', 'public.' || f, 'execute') then bad := bad || f || ' '; end if;
  end loop;
  perform pg_temp.expect(bad = '', 'open to visitors: ' || bad);
end $$;

select 'ALL PLAYER TESTS PASSED' as result;
