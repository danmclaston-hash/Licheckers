-- Players can delete their account. Nothing is erased for 30 days, so a
-- mistake (or a stolen phone) can be undone by signing in again.
--
-- After 30 days a daily job erases the person: name, email, sign-in,
-- payout name and number, ratings, and their name on old games. Money
-- records must be kept for the books, so an account that ever moved money
-- becomes an empty, locked shell with no personal details on it. An
-- account that never did is removed completely.

create table public.account_deletions (
  user_id uuid primary key references auth.users (id) on delete cascade,
  requested_at timestamptz not null default now(),
  delete_after timestamptz not null default now() + interval '30 days'
);
create index account_deletions_due on public.account_deletions (delete_after);
alter table public.account_deletions enable row level security;
grant select on public.account_deletions to authenticated;
grant all on public.account_deletions to service_role;
revoke insert, update, delete on public.account_deletions from anon, authenticated;
create policy "own deletion" on public.account_deletions for select
  to authenticated using ((select auth.uid()) = user_id);

-- Money that belongs to the player and could still be taken out. Test
-- money, and less than the smallest withdrawal (1000), does not count.
create function public._withdrawable(p_user uuid) returns bigint
language sql stable security definer set search_path = public as $$
  select case
    when exists (select 1 from public.payments where user_id = p_user
                 and provider = 'sandbox' and status = 'success') then 0
    when public.wallet_balance(p_user) < 1000 then 0
    else public.wallet_balance(p_user) end
$$;

-- What still ties a player to the platform, or null when nothing does.
create function public._deletion_blocker(p_user uuid) returns text
language sql stable security definer set search_path = public as $$
  select case
    when exists (select 1 from public.payments
                 where user_id = p_user and status = 'pending')
      then 'a payment is still in progress'
    when exists (select 1 from public.tournaments
                 where host_id = p_user and status in ('scheduled', 'running'))
      then 'finish or cancel your tournaments first'
    when exists (select 1 from public.tournament_entries e
                 join public.tournaments t on t.id = e.tournament_id
                 where e.user_id = p_user and e.status = 'paid'
                   and t.status in ('scheduled', 'running'))
      then 'leave your tournaments first'
    when public._withdrawable(p_user) > 0
      then 'withdraw your money first'
  end
$$;

-- Ask for the account to be deleted. Returns the day it will happen.
-- Asking twice does not start the 30 days again.
create function public.request_account_deletion() returns timestamptz
language plpgsql security definer set search_path = public as $$
declare
  me uuid := auth.uid();
  why text;
  due timestamptz;
begin
  if me is null then raise exception 'sign in first'; end if;
  perform public._lock_user(me);
  why := public._deletion_blocker(me);
  if why is not null then raise exception '%', why; end if;
  insert into public.account_deletions (user_id) values (me)
  on conflict (user_id) do nothing;
  select delete_after into due from public.account_deletions where user_id = me;
  return due;
end $$;

-- Changed your mind.
create function public.cancel_account_deletion() returns void
language sql security definer set search_path = public as $$
  delete from public.account_deletions where user_id = auth.uid()
$$;

-- Erase one person now. Only the daily job calls this.
create function public._erase_account(p_user uuid) returns void
language plpgsql security definer set search_path = public as $$
declare
  gone text := 'deleted_' || substr(replace(gen_random_uuid()::text, '-', ''), 1, 11);
begin
  -- Old games stay readable for the opponent, without this player's name.
  update public.games set white_id = 'deleted', white_name = 'deleted'
   where white_id = p_user::text;
  update public.games set black_id = 'deleted', black_name = 'deleted'
   where black_id = p_user::text;

  if exists (select 1 from public.wallet_ledger where user_id = p_user)
     or exists (select 1 from public.payments where user_id = p_user)
     or exists (select 1 from public.tournaments where host_id = p_user)
     or exists (select 1 from public.tournament_entries where user_id = p_user)
     or exists (select 1 from public.tournament_results where user_id = p_user) then
    delete from public.payout_details where user_id = p_user;
    delete from public.ratings where user_id = p_user;
    update public.profiles set username = gone, country = null where id = p_user;
    delete from auth.sessions where user_id = p_user;
    delete from auth.identities where user_id = p_user;
    -- A real date, because the sign-in service cannot read 'infinity'.
    update auth.users
       set email = gone || '@deleted.invalid', phone = null,
           encrypted_password = '', raw_user_meta_data = '{}',
           banned_until = now() + interval '100 years'
     where id = p_user;
    delete from public.account_deletions where user_id = p_user;
  else
    delete from auth.users where id = p_user; -- everything else follows
  end if;
end $$;

-- Erase every account whose 30 days are over. An account that became busy
-- again (money, a tournament) waits until that is settled.
create function public.erase_due_accounts() returns int
language plpgsql security definer set search_path = public as $$
declare r record; n int := 0;
begin
  for r in select user_id from public.account_deletions
            where delete_after <= now() order by delete_after limit 500
            for update skip locked loop
    perform public._lock_user(r.user_id);
    if public._deletion_blocker(r.user_id) is null then
      perform public._erase_account(r.user_id);
      n := n + 1;
    end if;
  end loop;
  return n;
end $$;

revoke execute on function public._withdrawable(uuid) from public, anon, authenticated;
revoke execute on function public._deletion_blocker(uuid) from public, anon, authenticated;
revoke execute on function public._erase_account(uuid) from public, anon, authenticated;
revoke execute on function public.erase_due_accounts() from public, anon, authenticated;
revoke execute on function public.request_account_deletion() from public, anon;
revoke execute on function public.cancel_account_deletion() from public, anon;
grant execute on function public.request_account_deletion() to authenticated;
grant execute on function public.cancel_account_deletion() to authenticated;

-- Every night at 03:17 UTC. pg_cron is part of every Supabase project; the
-- plain Postgres used for tests does not have it.
do $$ begin
  if exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    create extension if not exists pg_cron;
    perform cron.schedule('erase-due-accounts', '17 3 * * *',
                          'select public.erase_due_accounts()');
  end if;
end $$;
