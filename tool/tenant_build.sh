#!/usr/bin/env bash
# Build the organisation (tenant) app.
#
#   tool/tenant_build.sh <code> [apk|appbundle|ipa] [extra flutter args…]
#       An app made for one organisation: its name and Android package come from the admin
#       panel (Organisations → the organisation → Own app build), it opens straight into that
#       organisation and installs next to the main Daily Vedic Life app.
#
#   tool/tenant_build.sh --shared [apk|appbundle|ipa] [extra flutter args…]
#       The shared organisation app: people enter their organisation's code once.
#
# Needs API_BASE_URL (the server the app talks to) in the environment, or in the dart-define
# file given with DEFINES=config/prod.json. Colours, logo, title and features are not baked in:
# the app loads them from the server, so admin-panel changes need no new build. The launcher
# icon is the main app's; to use the organisation's, replace android/app/src/main/res/mipmap-*
# (the build values include its icon URL) before running this.
set -euo pipefail

cd "$(dirname "$0")/.."

code="${1:?usage: tool/tenant_build.sh <code>|--shared [apk|appbundle|ipa] [flutter args…]}"
kind="${2:-apk}"
shift $(( $# >= 2 ? 2 : 1 ))

defines=()
if [[ -n "${DEFINES:-}" ]]; then
  defines+=("--dart-define-from-file=$DEFINES")
  api="${API_BASE_URL:-$(sed -n 's/.*"API_BASE_URL"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$DEFINES" | head -1)}"
else
  api="${API_BASE_URL:?set API_BASE_URL (or DEFINES=path/to/defines.json)}"
fi
api="${api%/}"
[[ -n "${API_BASE_URL:-}" ]] && defines+=("--dart-define=API_BASE_URL=$api")

if [[ "$code" == "--shared" ]]; then
  app_id="${UPASONA_APP_ID:-com.softvence.org_management_app.org}"
  app_name="${UPASONA_APP_NAME:-Daily Vedic Life Org}"
else
  # Values set in the admin panel; anything missing gets a default made from the code.
  json="$(curl -fsS "$api/tenants/$code/build")" || { echo "No organisation '$code' at $api" >&2; exit 1; }
  read_json() { python3 -c 'import json,sys; v=json.load(sys.stdin).get(sys.argv[1]); print(v or "")' "$1" <<<"$json"; }
  app_name="${UPASONA_APP_NAME:-$(read_json appName)}"
  app_id="${UPASONA_APP_ID:-$(read_json androidPackage)}"
  [[ -z "$app_id" ]] && app_id="org.upasona.$(tr -c 'a-z0-9\n' '_' <<<"$code")"
  defines+=("--dart-define=TENANT_CODE=$code")
  icon="$(read_json iconUrl)"
  [[ -n "$icon" ]] && echo "Organisation icon (for the launcher icon): $icon"
fi

echo "Building $kind: $app_name ($app_id) against $api"
export UPASONA_APP_ID="$app_id" UPASONA_APP_NAME="$app_name"
flutter build "$kind" -t lib/main_tenant.dart "${defines[@]}" "$@"
