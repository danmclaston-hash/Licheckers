-- Sponsors: a person (the owner) looks at every sponsor before anybody sees
-- it, the host gets the fee back when it is refused, and the sponsor can be
-- shown how many players saw it.

alter table public.wallet_ledger drop constraint wallet_ledger_kind_check;
alter table public.wallet_ledger add constraint wallet_ledger_kind_check check (kind in (
  'deposit', 'withdrawal', 'withdrawal_reversal',
  'entry_fee', 'entry_refund', 'prize', 'prize_pool', 'pool_return',
  'host_payout', 'platform_fee', 'creation_fee', 'sponsor_fee', 'sponsor_refund'));

alter table public.tournaments
  add column sponsor_state text not null default 'none'
    check (sponsor_state in ('none', 'waiting', 'approved', 'refused')),
  add column sponsor_note text check (length(sponsor_note) <= 300);
create index tournaments_sponsor_waiting on public.tournaments (created_at) where sponsor_state = 'waiting';

-- The host may keep voice out of a tournament (players choose for themselves
-- anyway, see the game server).
alter table public.tournaments add column voice boolean not null default true;
create function public.set_tournament_voice(p_tournament text, p_on boolean) returns void
language sql security definer set search_path = public as $$
  update public.tournaments set voice = p_on
   where id = p_tournament and host_id = auth.uid() and status = 'scheduled' and starts_at > now()
$$;
revoke execute on function public.set_tournament_voice(text, boolean) from public, anon;
grant execute on function public.set_tournament_voice(text, boolean) to authenticated;

-- Only known fields of the right shape: names, a link that opens a normal
-- secure page, and pictures from our own store.
create function public._good_sponsor(s jsonb, p_host uuid) returns boolean
language sql immutable set search_path = public as $$
  select s ->> 'mode' in ('single', 'half')
     and length(trim(s ->> 'nameA')) between 1 and 40
     and (s ->> 'mode' = 'single' or length(trim(s ->> 'nameB')) between 1 and 40)
     and (select bool_and(k in ('mode', 'nameA', 'nameB', 'colourA', 'colourB', 'piecesA',
            'piecesB', 'board', 'linkA', 'linkB', 'logoA', 'logoB')) from jsonb_object_keys(s) k)
     and coalesce(s ->> 'colourA', '#000000') ~ '^#[0-9a-f]{6}$'
     and coalesce(s ->> 'colourB', '#000000') ~ '^#[0-9a-f]{6}$'
     and coalesce(s ->> 'linkA', 'https://a.ug') ~ '^https://[^\s"<>@]{4,200}$'
     and coalesce(s ->> 'linkB', 'https://a.ug') ~ '^https://[^\s"<>@]{4,200}$'
     and coalesce(s ->> 'logoA', p_host || '/x.png') ~ ('^' || p_host || '/[0-9a-z-]{1,40}\.(png|jpg|jpeg|webp)$')
     and coalesce(s ->> 'logoB', p_host || '/x.png') ~ ('^' || p_host || '/[0-9a-z-]{1,40}\.(png|jpg|jpeg|webp)$')
$$;

create function public._check_sponsor() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.sponsor is null then
    new.sponsor_state := 'none';
  elsif public._good_sponsor(new.sponsor, new.host_id) is not true then
    raise exception 'the sponsor is not complete';
  else
    new.sponsor_state := case when new.funded_by = 'platform' then 'approved' else 'waiting' end;
  end if;
  return new;
end $$;
create trigger tournaments_check_sponsor before insert on public.tournaments
  for each row execute function public._check_sponsor();

create function public._tell_owner_sponsor() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform public._notice(o.user_id, 'sponsor_waiting', jsonb_build_object('name', new.name))
     from public.owner o;
  return null;
end $$;
create trigger tournaments_tell_owner after insert on public.tournaments
  for each row when (new.sponsor_state = 'waiting') execute function public._tell_owner_sponsor();

-- The fee goes back when the sponsor was never shown: refused, or nobody
-- looked at it before the tournament was over.
create function public._refund_sponsor() returns trigger
language plpgsql security definer set search_path = public as $$
declare fee bigint := public.sponsor_fee(new.sponsor);
begin
  if new.funded_by = 'host' and fee > 0 then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (new.host_id, fee, 'sponsor_refund', new.id), (null, -fee, 'sponsor_refund', new.id)
    on conflict do nothing;
  end if;
  return null;
end $$;
create trigger tournaments_refund_sponsor after update of status, sponsor_state on public.tournaments
  for each row when (
    (new.sponsor_state = 'refused' and old.sponsor_state <> 'refused')
    or (new.sponsor_state = 'waiting' and new.status in ('finished', 'cancelled') and new.status <> old.status))
  execute function public._refund_sponsor();

create function public.owner_sponsors() returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  perform public._owner_only();
  return (select coalesce(jsonb_agg(x), '[]') from (
    select t.id, t.name, p.username as host, t.starts_at, t.sponsor, t.sponsor_state, t.sponsor_note,
           public.sponsor_fee(t.sponsor) as fee
      from public.tournaments t left join public.profiles p on p.id = t.host_id
     where t.sponsor_state <> 'none'
     order by (t.sponsor_state = 'waiting') desc, t.starts_at desc limit 50) x);
end $$;

create function public.owner_sponsor_answer(p_tournament text, p_yes boolean, p_note text default null)
returns void language plpgsql security definer set search_path = public as $$
declare t public.tournaments;
begin
  perform public._owner_only();
  if not p_yes and length(trim(coalesce(p_note, ''))) < 3 then raise exception 'say why'; end if;
  update public.tournaments
     set sponsor_state = case when p_yes then 'approved' else 'refused' end, sponsor_note = p_note
   where id = p_tournament and sponsor_state in ('waiting', 'approved')
     and sponsor_state <> (case when p_yes then 'approved' else 'refused' end)
     and status in ('scheduled', 'running')
  returning * into t;
  if not found then raise exception 'nothing to answer'; end if;
  insert into public.owner_log (action, about, note)
  values (case when p_yes then 'sponsor approved' else 'sponsor refused' end, t.host_id, t.id || ' ' || coalesce(p_note, ''));
  perform public._notice(t.host_id, case when p_yes then 'sponsor_approved' else 'sponsor_refused' end,
    jsonb_build_object('name', t.name));
end $$;

-- Every signed-in player counts once per tournament, so nobody can push the
-- numbers up. The sponsor gets totals, never names.
create table public.sponsor_views (
  tournament_id text not null references public.tournaments (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  seen_at timestamptz not null default now(),
  tapped_at timestamptz,
  primary key (tournament_id, user_id)
);
create index sponsor_views_user on public.sponsor_views (user_id);
alter table public.sponsor_views enable row level security;
revoke all on public.sponsor_views from anon, authenticated;
grant all on public.sponsor_views to service_role;

create function public.sponsor_seen(p_tournament text, p_tapped boolean default false) returns void
language sql security definer set search_path = public as $$
  insert into public.sponsor_views (tournament_id, user_id, tapped_at)
  select t.id, auth.uid(), case when p_tapped then now() end from public.tournaments t
   where t.id = p_tournament and t.sponsor_state = 'approved' and auth.uid() is not null
     and t.host_id <> auth.uid()
  on conflict (tournament_id, user_id) do update
    set tapped_at = coalesce(sponsor_views.tapped_at, excluded.tapped_at)
$$;

create function public.sponsor_report(p_tournament text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'players', (select count(*) from public.tournament_entries e where e.tournament_id = t.id and e.status = 'paid'),
    'seen', (select count(*) from public.sponsor_views v where v.tournament_id = t.id),
    'tapped', (select count(*) from public.sponsor_views v where v.tournament_id = t.id and v.tapped_at is not null))
    from public.tournaments t
   where t.id = p_tournament and (t.host_id = auth.uid() or public.is_owner())
$$;

revoke execute on function public._good_sponsor(jsonb, uuid), public._check_sponsor(),
  public._tell_owner_sponsor(), public._refund_sponsor() from public, anon, authenticated;
revoke execute on function public.owner_sponsors(), public.owner_sponsor_answer(text, boolean, text),
  public.sponsor_seen(text, boolean), public.sponsor_report(text) from public, anon;
grant execute on function public.owner_sponsors(), public.owner_sponsor_answer(text, boolean, text),
  public.sponsor_seen(text, boolean), public.sponsor_report(text) to authenticated;

-- The pictures. Anybody can look at one when they know its address. A host
-- can only add new ones in the own folder: never change one, so what the
-- owner approved is what the players see.
create function public.my_sponsor_pictures() returns bigint
language plpgsql stable security definer set search_path = public as $$
begin
  return (select count(*) from storage.objects
           where bucket_id = 'sponsors' and owner_id = auth.uid()::text);
end $$;
revoke execute on function public.my_sponsor_pictures() from public, anon;
grant execute on function public.my_sponsor_pictures() to authenticated;
do $$ begin
  if to_regclass('storage.buckets') is not null then
    insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
    values ('sponsors', 'sponsors', true, 2097152, array['image/png', 'image/jpeg', 'image/webp'])
    on conflict (id) do nothing;
    create policy "add own sponsor pictures" on storage.objects for insert to authenticated
      with check (bucket_id = 'sponsors'
        and name ~ ('^' || (select auth.uid()) || '/[0-9a-z-]{1,40}\.(png|jpg|jpeg|webp)$')
        and public.my_sponsor_pictures() < 40);
  end if;
end $$;
