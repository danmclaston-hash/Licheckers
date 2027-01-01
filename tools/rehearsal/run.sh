#!/usr/bin/env bash
# A rehearsal of a rated game and of tournaments with robot players, on this
# computer. It never touches the live game or the live database.
#
#   tools/rehearsal/run.sh "host=/tmp/pg port=5432 user=postgres"
#
# Needs: a local Postgres 16 server, python3 with psycopg, dart and wrangler
# (or set PYTHON and WRANGLER to their paths).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
CONN="$1" DB="licheckers_rehearsal"
export KEPT; KEPT="$(mktemp -d)"
export WRANGLER="${WRANGLER:-$(command -v wrangler)}"

(cd "$ROOT/server" && dart compile js -O2 -o cloudflare/hub.js bin/cloudflare.dart >/dev/null)
psql "$CONN" -q -c "drop database if exists $DB with (force)" -c "create database $DB"
for f in "$ROOT/supabase/tests/stub_supabase.sql" "$ROOT"/supabase/migrations/*.sql; do
  psql "$CONN dbname=$DB" -q -v ON_ERROR_STOP=1 -f "$f" >/dev/null
done
"${PYTHON:-python3}" "$ROOT/tools/rehearsal/rest.py" "$CONN dbname=$DB" 8791 &
trap 'kill $!; pkill -f tools/rehearsal/wrangler.toml || true' EXIT
echo "The log of the game server: $KEPT/server.log"
cd "$ROOT/server" && dart run tool/rehearsal.dart
