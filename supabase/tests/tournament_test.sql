-- A tournament from the first entry to the final table.
\set ON_ERROR_STOP on
set client_min_messages = warning;
create function pg_temp.expect(ok boolean, what text) returns void
language plpgsql as $$ begin if ok is not true then raise exception 'FAILED: %', what; end if; end $$;
create function pg_temp.id(n int) returns uuid language sql as $$ select ('00000000-0000-0000-0000-000000ce000' || n)::uuid $$;
create function pg_temp.as_user(n int) returns void language sql as $$
  select set_config('request.jwt.claim.sub', case when n is null then '' else pg_temp.id(n)::text end, false)
$$;
create function pg_temp.says(cmd text) returns text language plpgsql as $$
begin execute cmd; return 'ok'; exception when others then return sqlerrm; end $$;
create function pg_temp.told(k text) returns bigint language sql as $$
  select count(*) from public.notices where kind = k and sent_at is null
$$;
truncate public.notices, public.owner;

insert into auth.users (id, email, raw_user_meta_data)
select pg_temp.id(n), 't' || n || '@x.ug', jsonb_build_object('username', 'tour_' || n) from generate_series(1, 6) n;
insert into public.owner (user_id) values (pg_temp.id(1));
create function pg_temp.make(tid text, fmt text, fewest int) returns text language sql as $$
  select public.create_tournament(tid, 'Cup ' || tid, 'russian', fmt, 3, 2, now() + interval '2 hours',
    60, 3, 20, 0, 0, '{100}', null, fewest)
$$;

-- ---- enter, leave, reminders ----
select pg_temp.as_user(1);
select pg_temp.expect(pg_temp.says($$select pg_temp.make('CUPX', 'arena', 1)$$) like 'the smallest%', 'a cup for one player');
select pg_temp.expect(pg_temp.says($$select pg_temp.make('CUPX', 'arena', 21)$$) like 'the smallest%', 'more than the largest number');
select pg_temp.make('CUP1', 'arena', 3), pg_temp.make('CUP2', 'swiss', 2);
select pg_temp.as_user(2); select public.join_tournament('CUP1'); select public.join_tournament('CUP1');
select pg_temp.expect(pg_temp.told('tour_soon') = 1 and pg_temp.told('tour_now') = 1, 'one reminder before, one at the start');
select pg_temp.expect((select bool_and(send_at = (select starts_at from public.tournaments where id = 'CUP1') - interval '10 minutes')
  from public.notices where kind = 'tour_soon'), '10 minutes before');
select public.leave_tournament('CUP1');
select pg_temp.expect(pg_temp.told('tour_soon') + pg_temp.told('tour_now') = 0, 'left: no reminders');
select public.join_tournament('CUP1');
select pg_temp.as_user(3); select public.join_tournament('CUP1'); select public.join_tournament('CUP2');

-- ---- what everybody sees ----
select pg_temp.as_user(null);
set role anon;
select pg_temp.expect((select (x ->> 'joined')::int = 2 and x ->> 'host' = 'tour_1' and not (x ->> 'entered')::boolean
  and x #>> '{players,0,name}' = 'tour_2' and (x ->> 'entry_open')::boolean from public.tournament_page('CUP1') x), 'the page');
select pg_temp.expect(public.tournament_page('NONE') is null, 'no such tournament');
select pg_temp.expect(pg_temp.says($$select public.start_tournament('CUP1')$$) like 'permission denied%', 'only the server starts it');
reset role;
select pg_temp.as_user(3);
select pg_temp.expect((select (x ->> 'entered')::boolean from public.tournament_page('CUP1') x), 'entered');
select pg_temp.expect((select (x ->> 'entered')::boolean and (x ->> 'joined')::int = 1
  from jsonb_array_elements(public.tournament_list()) x where x ->> 'id' = 'CUP2'), 'the list');

-- ---- too few players: called off, and everybody is told ----
select pg_temp.expect(public.start_tournament('CUP1') = 'scheduled', 'not before its time');
update public.tournaments set starts_at = now() - interval '1 second' where id in ('CUP1', 'CUP2');
select pg_temp.expect(public.start_tournament('CUP1') = 'cancelled', 'two of three players');
select pg_temp.expect(public.start_tournament('CUP1') = 'cancelled', 'asked again');
select pg_temp.expect(pg_temp.told('tour_cancelled') = 2, 'both are told once');
select pg_temp.expect((select count(*) from public.notices where data ->> 'tour' = 'CUP1' and kind <> 'tour_cancelled' and sent_at is null) = 0, 'no reminder of it');
select pg_temp.expect(public.start_tournament('CUP2') = 'cancelled', 'one player alone');
select pg_temp.expect(public.start_tournament('NONE') = 'cancelled', 'gone');

-- ---- late entry ----
select pg_temp.as_user(1);
select pg_temp.make('LATE', 'arena', 2), pg_temp.make('SWIS', 'swiss', 2);
do $$ begin for n in 2..3 loop perform pg_temp.as_user(n), public.join_tournament('LATE'), public.join_tournament('SWIS'); end loop; end $$;
update public.tournaments set starts_at = now() - interval '1 minute' where id in ('LATE', 'SWIS');
select pg_temp.expect(public.start_tournament('LATE') = 'running' and public.start_tournament('SWIS') = 'running', 'they start');
select pg_temp.as_user(4);
select pg_temp.expect(pg_temp.says($$select public.join_tournament('LATE')$$) = 'ok', 'late to a free Arena');
select pg_temp.expect(pg_temp.says($$select public.join_tournament('SWIS')$$) = 'this tournament is not open', 'late to a Swiss');
select pg_temp.expect((select count(*) from public.notices where user_id = pg_temp.id(4)) = 0, 'no reminder when it runs');
update public.tournaments set starts_at = now() - interval '31 minutes' where id = 'LATE';
select pg_temp.as_user(5);
select pg_temp.expect(pg_temp.says($$select public.join_tournament('LATE')$$) = 'this tournament is not open', 'the second half');
update public.tournaments set starts_at = now() - interval '1 minute', fee_ugx = 1000 where id = 'LATE';
select pg_temp.expect(pg_temp.says($$select public.join_tournament('LATE')$$) = 'this tournament is not open', 'late to a paid one');
update public.tournaments set fee_ugx = 0 where id = 'LATE';

-- ---- the end ----
select public.finish_tournament('LATE', jsonb_build_array(
  jsonb_build_object('user_id', pg_temp.id(3), 'rank', 1, 'points', 9),
  jsonb_build_object('user_id', pg_temp.id(4), 'rank', 2, 'points', 3),
  jsonb_build_object('user_id', pg_temp.id(2), 'rank', 3, 'points', 0)));
select pg_temp.expect((select x ->> 'status' = 'finished' and x #>> '{results,0,name}' = 'tour_3'
  and x #>> '{results,2,points}' = '0' and jsonb_array_length(x -> 'results') = 3
  from public.tournament_page('LATE') x), 'the final table');
select pg_temp.expect((select x ->> 'status' from jsonb_array_elements(public.tournament_list()) with ordinality j (x, n)
  order by n desc limit 1) = 'finished', 'finished ones last');
select ' ALL TOURNAMENT TESTS PASSED';
