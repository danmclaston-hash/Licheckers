-- The secret number of a guest does not stay in the public list of games.
begin;
insert into public.games (id, variant, white_id, black_id, white_name, black_name, base_min, inc_sec, rated, result, reason, pdn)
values ('gn1', 'russian', 'g_zzzzzzzzzzzzzzzzzzzz', '41a88254-1f49-43c4-bacd-aff49a1ae5bd', 'Guest zzzz', 'x', 5, 3, false, 'draw', '', '');
\ir ../migrations/20270101040000_guest_numbers.sql
\ir ../migrations/20270101040000_guest_numbers.sql
do $$ begin
  -- The same number as in packages/licheckers_shared/test/shared_test.dart.
  if (select (white_id, black_id) from public.games where id = 'gn1')
     is distinct from ('g_0ec8716f6d87ba316637'::text, '41a88254-1f49-43c4-bacd-aff49a1ae5bd'::text) then
    raise exception 'guest number';
  end if;
end $$;
rollback;
select ' ALL GUEST NUMBER TESTS PASSED';
