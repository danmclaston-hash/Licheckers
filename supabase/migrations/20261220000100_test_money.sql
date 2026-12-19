-- Test money (the "sandbox" network) lets people try the wallet before the
-- real networks are connected. It must never become real money: an account
-- that ever received test money can never withdraw.
create or replace function public.request_withdrawal(p_amount bigint, p_key text)
returns uuid
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  d public.payout_details;
  pid uuid;
begin
  if me is null then raise exception 'sign in first'; end if;
  if p_amount < 1000 then raise exception 'minimum withdrawal is 1000'; end if;
  if exists (select 1 from public.payments
             where user_id = me and provider = 'sandbox' and status = 'success') then
    raise exception 'test money cannot be withdrawn';
  end if;
  select * into d from public.payout_details where user_id = me;
  if not found then raise exception 'add your payout details first'; end if;
  if d.changed_at > now() - make_interval(hours => public.payout_hold_hours()) then
    raise exception 'payout details changed recently';
  end if;
  perform public._lock_user(me);
  if public.wallet_balance(me) < p_amount then
    raise exception 'not enough money in the wallet';
  end if;
  insert into public.payments (user_id, direction, provider, msisdn, amount, idempotency_key)
  values (me, 'out', d.provider, d.msisdn, p_amount, p_key)
  returning id into pid;
  insert into public.wallet_ledger (user_id, amount, kind, ref)
  values (me, -p_amount, 'withdrawal', pid::text);
  return pid;
end $$;
revoke execute on function public.request_withdrawal(bigint, text) from public, anon;
grant execute on function public.request_withdrawal(bigint, text) to authenticated;
