-- The games of guests carried the secret number of the guest's device, and
-- everybody may read games. Now they carry a number made from it, the same
-- way as the server and the app do it (packages/licheckers_shared, guest.dart).
-- A number that is already made stays, so this can run twice.
create function public._guest_number(p text) returns text
language sql immutable set search_path = public as $$
  select case when p ~ '^g_[A-Za-z0-9]{16,40}$' and p !~ '^g_[0-9a-f]{20}$'
    then 'g_' || left(encode(sha256(convert_to(p, 'UTF8')), 'hex'), 20) else p end
$$;
update public.games
   set white_id = public._guest_number(white_id), black_id = public._guest_number(black_id)
 where white_id like 'g\_%' or black_id like 'g\_%';
drop function public._guest_number(text);
