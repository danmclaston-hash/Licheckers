-- What follows a player from one device to the next: settings, finished
-- lessons and puzzle progress. One small JSON value per kind, written by the
-- app (lib/src/online/cloud_sync.dart). Nothing here gives any advantage or
-- touches money or online ratings, so the player may write it directly.

create table public.player_data (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  key text not null check (key in ('settings', 'lessons', 'puzzles')),
  value jsonb not null check (octet_length(value::text) <= 65536),
  primary key (user_id, key)
);
alter table public.player_data enable row level security;
revoke all on public.player_data from anon, authenticated;
grant select, insert, update on public.player_data to authenticated;
grant all on public.player_data to service_role;
create policy "read own data" on public.player_data for select
  to authenticated using (user_id = (select auth.uid()));
create policy "add own data" on public.player_data for insert
  to authenticated with check (user_id = (select auth.uid()));
create policy "change own data" on public.player_data for update
  to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Erasing an account removes this too (the only new line: player_data).
create or replace function public._erase_account(p_user uuid) returns void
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
    delete from public.player_data where user_id = p_user;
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
