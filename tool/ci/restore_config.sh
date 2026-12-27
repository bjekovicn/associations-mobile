#!/usr/bin/env bash
# From flutter-guidelines templates/ci/restore_config.sh. The shared workflows run it before `flutter pub get`.
# Secrets arrive as JSON in SECRETS_JSON; a missing one fails the run here, not after the build.
set -euo pipefail

secret() {
  local value
  value="$(jq -r --arg k "$1" '.[$k] // empty' <<< "$SECRETS_JSON")"
  [ -n "$value" ] || { echo "::error::Missing secret $1"; exit 1; }
  printf '%s' "$value"
}

# .env holds the AdMob IDs and URLs (lib/core/config/app_config.dart)
secret FLUTTER_ENV_B64 | base64 --decode > .env
secret FIREBASE_OPTIONS_DART_B64 | base64 --decode > lib/firebase_options.dart
mkdir -p android/app
secret GOOGLE_SERVICES_JSON_B64 | base64 --decode > android/app/google-services.json

# The rewarded ad unit has its own secret, so it can be changed without the whole .env.
printf '\nREWARDED_ID=%s\n' "$(secret REWARDED_ID)" >> .env
