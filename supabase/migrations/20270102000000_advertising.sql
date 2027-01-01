-- The advertising page: new prices, words or a logo on the pieces, piece
-- colours, a soft background, and the brand in the list of tournaments.

-- The one place for the prices, in UGX. Must match
-- app/lib/src/tournament/tournament_rules.dart (test/tournament_rules_test.dart
-- reads this file).
create or replace function public.licheckers_fees() returns jsonb
language sql immutable set search_path = public as $$
  select jsonb_build_object('creation', 3700, 'cut_percent', 15,
                            'theme', 120000, 'pieces', 40000, 'wall', 20000)
$$;

-- Worked out here, never trusted from the app. Every brand pays for its own
-- strip and its own pieces; the background is paid once.
create or replace function public.sponsor_fee(p_sponsor jsonb) returns bigint
language sql immutable set search_path = public as $$
  select case when p_sponsor ->> 'mode' in ('single', 'half') then
      (f ->> 'theme')::bigint * (case when half then 2 else 1 end)
    + (f ->> 'pieces')::bigint * (coalesce((p_sponsor ->> 'piecesA')::boolean, false)::int
                                + (half and coalesce((p_sponsor ->> 'piecesB')::boolean, false))::int)
    + case when p_sponsor ? 'wall' then (f ->> 'wall')::bigint else 0 end
    else 0 end::bigint
  from (select public.licheckers_fees() as f, coalesce(p_sponsor ->> 'mode' = 'half', false) as half) x
$$;

-- Only known fields of the right shape, and nothing on the pieces that was
-- not paid for.
create or replace function public._good_sponsor(s jsonb, p_host uuid) returns boolean
language sql immutable set search_path = public as $$
  select s ->> 'mode' in ('single', 'half')
     and length(trim(s ->> 'nameA')) between 1 and 40
     and (s ->> 'mode' = 'single' or length(trim(s ->> 'nameB')) between 1 and 40)
     and (select bool_and(case
            when k in ('mode', 'nameA', 'nameB') then jsonb_typeof(v) = 'string'
            when k in ('piecesA', 'piecesB') then jsonb_typeof(v) = 'boolean'
            when k in ('colourA', 'colourB', 'pieceA', 'pieceB') then v #>> '{}' ~ '^#[0-9a-f]{6}$'
            when k in ('linkA', 'linkB') then v #>> '{}' ~ '^https://[^\s"<>@]{4,200}$'
            when k in ('wordsA', 'wordsB') then jsonb_typeof(v) = 'string' and length(v #>> '{}') <= 16
            when k = 'board' then v #>> '{}' ~ '^[a-z-]{1,20}$'
            when k in ('logoA', 'logoB', 'stampA', 'stampB', 'wall')
              then v #>> '{}' ~ ('^' || p_host || '/[0-9a-z-]{1,40}\.(png|jpg|jpeg|webp)$')
            else false end) from jsonb_each(s) as e(k, v))
     and (coalesce((s ->> 'piecesA')::boolean, false)
          or not s ?| (case when s ->> 'mode' = 'single'
                then array['wordsA', 'wordsB', 'stampA', 'stampB', 'pieceA', 'pieceB']
                else array['wordsA', 'stampA', 'pieceA'] end))
     and (s ->> 'mode' = 'single' or coalesce((s ->> 'piecesB')::boolean, false)
          or not s ?| array['wordsB', 'stampB', 'pieceB'])
$$;

-- What goes back is what was paid, also when the prices changed since then.
create function public._sponsor_paid(p_tournament text) returns bigint
language sql stable security definer set search_path = public as $$
  select coalesce(-sum(amount), 0)::bigint from public.wallet_ledger
   where ref = p_tournament and kind = 'sponsor_fee' and user_id is not null
$$;
revoke execute on function public._sponsor_paid(text) from public, anon, authenticated;

create or replace function public._refund_sponsor() returns trigger
language plpgsql security definer set search_path = public as $$
declare fee bigint := public._sponsor_paid(new.id);
begin
  if fee > 0 then
    insert into public.wallet_ledger (user_id, amount, kind, ref)
    values (new.host_id, fee, 'sponsor_refund', new.id), (null, -fee, 'sponsor_refund', new.id)
    on conflict do nothing;
  end if;
  return null;
end $$;

create or replace function public.owner_sponsors() returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  perform public._owner_only();
  return (select coalesce(jsonb_agg(x), '[]') from (
    select t.id, t.name, p.username as host, t.variant, t.starts_at, t.sponsor, t.sponsor_state, t.sponsor_note,
           public._sponsor_paid(t.id) as fee
      from public.tournaments t left join public.profiles p on p.id = t.host_id
     where t.sponsor_state <> 'none'
     order by (t.sponsor_state = 'waiting') desc, t.starts_at desc limit 50) x);
end $$;

-- The brands that everybody may see in the list: only approved ones.
create function public._brands(t public.tournaments) returns jsonb
language sql immutable set search_path = public as $$
  select case when t.sponsor_state = 'approved' then jsonb_strip_nulls(jsonb_build_object(
    'a', jsonb_build_object('name', t.sponsor ->> 'nameA', 'colour', t.sponsor ->> 'colourA', 'logo', t.sponsor ->> 'logoA'),
    'b', case when t.sponsor ->> 'mode' = 'half' then
         jsonb_build_object('name', t.sponsor ->> 'nameB', 'colour', t.sponsor ->> 'colourB', 'logo', t.sponsor ->> 'logoB') end))
  end
$$;
revoke execute on function public._brands(public.tournaments) from public, anon, authenticated;

create or replace function public.tournament_list() returns jsonb
language sql stable security definer set search_path = public as $$
  select coalesce(jsonb_agg(to_jsonb(x) - '{at,sponsor,sponsor_state,sponsor_note,funded_by}'::text[]), '[]') from (
    select t.*, (select count(*) from public.tournament_entries e
                  where e.tournament_id = t.id and e.status = 'paid') as joined,
           exists (select 1 from public.tournament_entries e
                    where e.tournament_id = t.id and e.status = 'paid'
                      and e.user_id = (select auth.uid())) as entered
      from ((select o.*, public._brands(o) as brands, o.starts_at as at from public.tournaments o
              where o.status in ('scheduled', 'running') order by o.starts_at limit 50)
            union all
            (select f.*, public._brands(f), 'infinity'::timestamptz as at from public.tournaments f
              where f.status = 'finished' order by f.starts_at desc limit 5)) t
     order by t.at, t.starts_at desc) x
$$;
