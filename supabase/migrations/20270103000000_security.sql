-- Security that players hardly notice. The app asks for the old password and
-- so on; these rules hold when somebody goes around the app with a stolen
-- sign-in.
--
-- "Fresh" means: this person typed the password, or signed in with Google, a
-- few minutes ago. A stolen sign-in is old and cannot be made fresh.

-- When the person behind this request last showed who they are.
create function public._proved_at() returns timestamptz
language sql stable security definer set search_path = public as $$
  select coalesce((select max(c.created_at) from auth.mfa_amr_claims c where c.session_id = s.id), s.created_at)
    from auth.sessions s
   where s.id = (auth.jwt() ->> 'session_id')::uuid and s.user_id = auth.uid()
$$;

-- The app knows this message: it asks, and then tries again.
create function public._prove(p_within interval) returns void
language plpgsql stable security definer set search_path = public as $$
begin
  if coalesce(public._proved_at(), '-infinity') < now() - p_within then
    raise exception 'prove it is you';
  end if;
end $$;
revoke execute on function public._proved_at(), public._prove(interval) from public, anon, authenticated;

-- What happened to an account, for its own player to see.
create table public.security_events (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users (id) on delete cascade,
  kind text not null check (kind in ('password_changed', 'payout_changed')),
  at timestamptz not null default now()
);
create index security_events_user on public.security_events (user_id, at desc);
alter table public.security_events enable row level security;
revoke all on public.security_events from anon, authenticated;
grant all on public.security_events to service_role;

alter table public.notices drop constraint notices_kind_check;
alter table public.notices add constraint notices_kind_check check (kind in (
  'friend_asked', 'friend_accepted',
  'match_asked', 'match_accepted', 'match_cancelled', 'match_soon', 'match_now',
  'sponsor_waiting', 'sponsor_approved', 'sponsor_refused', 'invite_here',
  'tour_soon', 'tour_now', 'tour_cancelled', 'password_changed', 'payout_changed'));

create function public._security_event(p_user uuid, p_kind text) returns void
language plpgsql security definer set search_path = public as $$
begin
  insert into public.security_events (user_id, kind) values (p_user, p_kind);
  perform public._notice(p_user, p_kind, '{}');
end $$;
revoke execute on function public._security_event(uuid, text) from public, anon, authenticated;

-- ---------------------------------------------------------------------
-- The sign-in service itself (it connects as supabase_auth_admin). The
-- database and its migrations are not held back, so the owner of the project
-- can always repair an account in the SQL editor.
-- ---------------------------------------------------------------------
create function public._guard_sign_in() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if session_user <> 'supabase_auth_admin' then return new; end if;
  if tg_op = 'INSERT' then
    -- Until the app sends emails nobody can show that an address is theirs.
    -- With a password account somebody could wait inside the address of
    -- another person, who then signs in with Google and shares the account.
    if coalesce(new.encrypted_password, '') <> '' then
      raise exception 'new accounts start with Google';
    end if;
    return new;
  end if;
  if new.email is distinct from old.email
     or (coalesce(new.email_change, '') <> '' and new.email_change is distinct from old.email_change) then
    raise exception 'an email address cannot be changed yet';
  end if;
  if new.encrypted_password is distinct from old.encrypted_password
     and not exists (select 1 from auth.sessions s
                      where s.user_id = new.id and s.created_at > now() - interval '15 minutes') then
    raise exception 'prove it is you';
  end if;
  return new;
end $$;
create trigger guard_sign_in before insert or update of email, email_change, encrypted_password on auth.users
  for each row execute function public._guard_sign_in();

create function public._password_changed() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if session_user = 'supabase_auth_admin' then
    perform public._security_event(new.id, 'password_changed');
  end if;
  return null;
end $$;
create trigger password_changed after update of encrypted_password on auth.users
  for each row when (new.encrypted_password is distinct from old.encrypted_password)
  execute function public._password_changed();

-- ---------------------------------------------------------------------
-- The number that prizes go to
-- ---------------------------------------------------------------------
create or replace function public.touch_payout_details() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT'
     or new.legal_name is distinct from old.legal_name
     or new.provider is distinct from old.provider
     or new.country is distinct from old.country
     or new.msisdn is distinct from old.msisdn then
    if auth.uid() is not null then
      perform public._prove(interval '15 minutes');
    end if;
    new.changed_at := now();
    new.name_checked := false; -- a new number must be checked again
    perform public._security_event(new.user_id, 'payout_changed');
  else
    new.changed_at := old.changed_at; -- the app cannot move the clock
  end if;
  return new;
end $$;

revoke all on public.payout_details from anon, authenticated;
grant select, insert, update on public.payout_details to authenticated;

-- ---------------------------------------------------------------------
-- The owner's pages show other people's data and money: once a day the
-- owner signs in again. There is always a way in:
--   1. Sign in with Google again (the app asks).
--   2. Supabase > SQL Editor:  update public.owner set ask_again = null;
-- ---------------------------------------------------------------------
alter table public.owner add column ask_again interval default '24 hours';
create or replace function public._owner_only() returns void
language plpgsql stable security definer set search_path = public as $$
declare w interval;
begin
  select ask_again into w from public.owner where user_id = auth.uid();
  if not found then
    raise exception 'owner only' using errcode = '42501';
  end if;
  if w is not null then perform public._prove(w); end if;
end $$;

-- ---------------------------------------------------------------------
-- My sign-ins: every device, and a way to put one out
-- ---------------------------------------------------------------------
create function public.my_security() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'password', (select coalesce(encrypted_password, '') <> '' from auth.users where id = auth.uid()),
    'fresh', coalesce(public._proved_at() > now() - interval '10 minutes', false),
    'devices', (select coalesce(jsonb_agg(jsonb_build_object(
                    'id', s.id, 'agent', left(s.user_agent, 300), 'since', s.created_at, 'seen', s.seen,
                    'here', s.id = (auth.jwt() ->> 'session_id')::uuid) order by s.seen desc), '[]')
                  from (select id, user_agent, created_at,
                               greatest(created_at, refreshed_at at time zone 'utc') as seen
                          from auth.sessions
                         where user_id = auth.uid() and (not_after is null or not_after > now())
                         order by seen desc limit 30) s),
    'events', (select coalesce(jsonb_agg(jsonb_build_object('kind', e.kind, 'at', e.at) order by e.at desc), '[]')
                 from (select kind, at from public.security_events
                        where user_id = auth.uid() order by at desc limit 10) e))
   where auth.uid() is not null
$$;

create function public.sign_out_device(p_id uuid) returns void
language sql security definer set search_path = public as $$
  delete from auth.sessions where id = p_id and user_id = auth.uid()
$$;

revoke execute on function public._guard_sign_in(), public._password_changed() from public, anon, authenticated;
revoke execute on function public.my_security(), public.sign_out_device(uuid) from public, anon;
grant execute on function public.my_security(), public.sign_out_device(uuid) to authenticated;

-- An erased account forgets its security events too.
create function public._forget_security() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  delete from public.security_events where user_id = new.id;
  return null;
end $$;
create trigger erased_forgets_security after update of banned_until on auth.users
  for each row when (new.email like '%@deleted.invalid') execute function public._forget_security();
revoke execute on function public._forget_security() from public, anon, authenticated;
