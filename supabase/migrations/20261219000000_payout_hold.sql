-- Safety hold on payout details.
--
-- If someone gets into a player's account, the first thing they would do
-- is change the payout number to their own and take the money out. So
-- after the payout details are added or changed, withdrawals wait 48
-- hours. The real owner has time to notice (and to contact support).

alter table public.payout_details
  add column if not exists changed_at timestamptz not null default now();

create or replace function public.touch_payout_details() returns trigger
language plpgsql as $$
begin
  if tg_op = 'INSERT'
     or new.legal_name is distinct from old.legal_name
     or new.provider is distinct from old.provider
     or new.msisdn is distinct from old.msisdn then
    new.changed_at := now();
    new.name_checked := false; -- a new number must be checked again
  else
    new.changed_at := old.changed_at; -- the app cannot move the clock
  end if;
  return new;
end $$;

drop trigger if exists payout_details_touch on public.payout_details;
create trigger payout_details_touch before insert or update on public.payout_details
  for each row execute function public.touch_payout_details();

create function public.payout_hold_hours() returns int language sql immutable as $$
  select 48
$$;

-- request_withdrawal again, now refusing during the hold.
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
