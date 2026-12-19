-- Hardening from Supabase's security check.
-- Supabase gives every new function to "anon" (not signed in) directly,
-- so revoking from "public" was not enough. Signed-out visitors may only
-- read; every money or tournament function needs a signed-in player.
revoke execute on function public.my_balance() from public, anon;
revoke execute on function public.create_tournament(text, text, text, text, int, int,
  timestamptz, int, int, int, bigint, bigint, int[], jsonb) from public, anon;
revoke execute on function public.join_tournament(text) from public, anon;
revoke execute on function public.leave_tournament(text) from public, anon;
revoke execute on function public.cancel_tournament(text) from public, anon;
revoke execute on function public.request_withdrawal(bigint, text) from anon;
-- Only the sign-up trigger runs this, never a person.
revoke execute on function public.handle_new_user() from public, anon, authenticated;
revoke execute on function public.touch_payout_details() from public, anon, authenticated;

-- Fixed search paths, so no one can swap in look-alike tables.
alter function public._lock_user(uuid) set search_path = public;
alter function public._sum_ints(int[]) set search_path = public;
alter function public.licheckers_fees() set search_path = public;
alter function public.sponsor_fee(jsonb) set search_path = public;
alter function public.touch_payout_details() set search_path = public;
alter function public.payout_hold_hours() set search_path = public;
