#!/usr/bin/env bash
# Builds everything the Cloudflare Worker serves (wrangler.toml runs this
# before each deploy):
#   app/build/web             the web app, talking to the game server at /ws
#   server/cloudflare/hub.js  the game server, Dart compiled to JavaScript
# Uses the flutter on PATH, or installs the pinned version once.
set -euo pipefail
FLUTTER_VERSION=3.50.3
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SUPABASE_URL="${SUPABASE_URL:-https://pwasdcosnotwpaecyihl.supabase.co}"
SUPABASE_ANON_KEY="${SUPABASE_ANON_KEY:-sb_publishable_f9gLvrDQskON9c-Fmyk0cA_87kvUFIb}"
# Invite links point here, where online play lives.
SITE_URL="${SITE_URL:-https://licheckers.danmclaston.workers.dev/}"

if ! command -v flutter >/dev/null; then
  SDK="${FLUTTER_HOME:-$HOME/flutter-$FLUTTER_VERSION}"
  if [ ! -x "$SDK/bin/flutter" ]; then
    echo "Installing Flutter $FLUTTER_VERSION..."
    git -c advice.detachedHead=false clone --quiet --depth 1 --branch "$FLUTTER_VERSION" \
      https://github.com/flutter/flutter.git "$SDK"
  fi
  export PATH="$SDK/bin:$PATH"
fi
# Print the version whole: cutting the output short (| head) breaks the
# pipe and makes Flutter crash.
flutter --version --suppress-analytics

echo "Bot worker"
(cd "$ROOT/packages/checkers_engine" && dart pub get >/dev/null &&
  dart compile js -O2 -o ../../app/web/bot_worker.js bin/bot_worker.dart >/dev/null)

echo "Web app"
(cd "$ROOT/app" && flutter pub get >/dev/null &&
  flutter build web --release --no-web-resources-cdn --base-href / \
    --dart-define=SUPABASE_URL="$SUPABASE_URL" \
    --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY" \
    --dart-define=GAME_SERVER=/ws \
    --dart-define=SITE_URL="$SITE_URL" &&
  dart run tool/offline.dart)

echo "Game server"
(cd "$ROOT/server" && dart pub get >/dev/null &&
  dart compile js -O2 -o cloudflare/hub.js bin/cloudflare.dart >/dev/null)
rm -f "$ROOT/server/cloudflare/hub.js.deps" "$ROOT/server/cloudflare/hub.js.map"
echo "Built."
