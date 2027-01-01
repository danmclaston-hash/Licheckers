-- Only for testing the migrations on a plain Postgres (tools/test_sql.sh):
-- the few Supabase parts they use. A real Supabase project has these.
-- Roles belong to the whole server, so they may exist from an earlier run.
do $$ begin create role anon nologin; exception when duplicate_object then null; end $$;
do $$ begin create role authenticated nologin; exception when duplicate_object then null; end $$;
do $$ begin create role service_role nologin bypassrls; exception when duplicate_object then null; end $$;
create schema auth;
create table auth.users (
  id uuid primary key, email text, phone text, encrypted_password text, email_change text,
  banned_until timestamptz, raw_user_meta_data jsonb default '{}');
create table auth.sessions (
  id uuid primary key default gen_random_uuid(), user_id uuid references auth.users (id) on delete cascade,
  created_at timestamptz default now(), refreshed_at timestamp, not_after timestamptz, user_agent text);
create table auth.mfa_amr_claims (
  session_id uuid references auth.sessions (id) on delete cascade, authentication_method text,
  created_at timestamptz default now());
create table auth.identities (id serial, user_id uuid references auth.users (id) on delete cascade);
create function auth.uid() returns uuid language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;
-- Every test person is signed in a moment ago, in a session with their own id.
create function auth.signed_in() returns trigger language plpgsql as $$
begin
  insert into auth.sessions (id, user_id) values (new.id, new.id);
  return null;
end $$;
create trigger signed_in after insert on auth.users for each row execute function auth.signed_in();
create function auth.jwt() returns jsonb language sql stable as $$
  select jsonb_build_object('session_id', coalesce(
    nullif(current_setting('request.jwt.claim.session_id', true), ''),
    nullif(current_setting('request.jwt.claim.sub', true), '')))
$$;
do $$ begin create role supabase_auth_admin nologin; exception when duplicate_object then null; end $$;
grant usage on schema auth to supabase_auth_admin;
grant all on all tables in schema auth to supabase_auth_admin;
grant usage on schema auth to anon, authenticated, service_role;
grant usage on schema public to anon, authenticated, service_role;
alter default privileges in schema public grant select on tables to anon, authenticated;
alter default privileges in schema public grant all on tables to service_role;
alter default privileges in schema public grant execute on functions to anon, authenticated, service_role;
create schema storage;
create table storage.buckets (
  id text primary key, name text, public boolean, file_size_limit bigint, allowed_mime_types text[]);
create table storage.objects (
  id uuid primary key default gen_random_uuid(), bucket_id text references storage.buckets (id),
  name text, owner_id text, unique (bucket_id, name));
alter table storage.objects enable row level security;
grant usage on schema storage to anon, authenticated, service_role;
grant all on storage.objects to anon, authenticated, service_role;
