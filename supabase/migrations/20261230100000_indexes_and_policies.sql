-- Found by the Supabase performance advisor, fixed while the tables are empty.

-- "My tournaments" and account deletion look these up by player.
create index tournament_entries_user on public.tournament_entries (user_id);
create index tournament_results_user on public.tournament_results (user_id);
create index tournaments_host on public.tournaments (host_id);

-- Who is asking is worked out once per query, not once per row.
alter policy "edit own profile" on public.profiles
  using (id = (select auth.uid())) with check (id = (select auth.uid()));
alter policy "own payout details" on public.payout_details
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
alter policy "own ledger" on public.wallet_ledger
  using (user_id = (select auth.uid()));
alter policy "own payments" on public.payments
  using (user_id = (select auth.uid()));
