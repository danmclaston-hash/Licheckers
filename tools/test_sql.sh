#!/bin/sh
# Runs the database migrations and the money tests on a throw-away
# Postgres database. Usage: tools/test_sql.sh "psql connection options"
# Example: tools/test_sql.sh "-h localhost -p 5432 -U postgres"
set -e
DB=licheckers_test_$$
psql $1 -q -c "create database $DB" >/dev/null
trap 'psql $1 -q -c "drop database $DB" >/dev/null' EXIT
psql $1 -q -v ON_ERROR_STOP=1 -d $DB -f supabase/tests/stub_supabase.sql
for f in supabase/migrations/*.sql; do
  psql $1 -q -v ON_ERROR_STOP=1 -d $DB -f "$f"
done
psql $1 -q -v ON_ERROR_STOP=1 -d $DB -f supabase/tests/money_test.sql
psql $1 -q -v ON_ERROR_STOP=1 -d $DB -f supabase/tests/delete_account_test.sql
psql $1 -q -v ON_ERROR_STOP=1 -d $DB -f supabase/tests/players_test.sql
psql $1 -q -v ON_ERROR_STOP=1 -d $DB -f supabase/tests/social_test.sql
psql $1 -q -v ON_ERROR_STOP=1 -d $DB -f supabase/tests/profile_test.sql
psql $1 -q -v ON_ERROR_STOP=1 -d $DB -f supabase/tests/guest_numbers_test.sql
psql $1 -q -v ON_ERROR_STOP=1 -d $DB -f supabase/tests/tournament_test.sql
psql $1 -q -v ON_ERROR_STOP=1 -d $DB -f supabase/tests/security_test.sql
