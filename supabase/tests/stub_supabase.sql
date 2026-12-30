-- Only for testing the migrations on a plain Postgres (tools/test_sql.sh):
-- the few Supabase parts they use. A real Supabase project has these.
-- Roles belong to the whole server, so they may exist from an earlier run.
do $$ begin create role anon nologin; exception when duplicate_object then null; end $$;
do $$ begin create role authenticated nologin; exception when duplicate_object then null; end $$;
do $$ begin create role service_role nologin bypassrls; exception when duplicate_object then null; end $$;
create schema auth;
create table auth.users (
  id uuid primary key, email text, phone text, encrypted_password text,
  banned_until timestamptz, raw_user_meta_data jsonb default '{}');
create table auth.sessions (id serial, user_id uuid references auth.users (id) on delete cascade);
create table auth.identities (id serial, user_id uuid references auth.users (id) on delete cascade);
create function auth.uid() returns uuid language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;
grant usage on schema auth to anon, authenticated, service_role;
grant usage on schema public to anon, authenticated, service_role;
alter default privileges in schema public grant select on tables to anon, authenticated;
alter default privileges in schema public grant all on tables to service_role;
