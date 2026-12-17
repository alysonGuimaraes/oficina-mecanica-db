#!/usr/bin/env bash
# Builds a single SQL file for `gcloud sql import sql` on a fresh database:
#   BEGIN; migrations in version order; grants; (optional) bootstrap admin; COMMIT;
#
# Usage: scripts/build-import.sh <output-file>
# Environment:
#   BOOTSTRAP_ADMIN          "true" to include the bootstrap admin seed (default: false)
#   BOOTSTRAP_ADMIN_EMAIL    required when BOOTSTRAP_ADMIN=true
#   BOOTSTRAP_ADMIN_PASSWORD required when BOOTSTRAP_ADMIN=true (min. 6 characters)
#   PASSWORD_ADDITIONAL_KEY  pepper used by the API PasswordEncrypter (required when BOOTSTRAP_ADMIN=true)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="${1:?usage: build-import.sh <output-file>}"
BOOTSTRAP="${BOOTSTRAP_ADMIN:-false}"

{
  echo "BEGIN;"

  for file in "$ROOT"/migrations/V*.sql; do
    echo "-- $(basename "$file")"
    cat "$file"
    echo
  done

  echo "-- grants"
  cat "$ROOT/users/grants.sql"
  echo

  if [ "$BOOTSTRAP" = "true" ]; then
    EMAIL="${BOOTSTRAP_ADMIN_EMAIL:?BOOTSTRAP_ADMIN_EMAIL is required}"
    PASSWORD="${BOOTSTRAP_ADMIN_PASSWORD:?BOOTSTRAP_ADMIN_PASSWORD is required}"
    PEPPER="${PASSWORD_ADDITIONAL_KEY:?PASSWORD_ADDITIONAL_KEY is required}"

    if [ "${#PASSWORD}" -lt 6 ]; then
      echo "BOOTSTRAP_ADMIN_PASSWORD must have at least 6 characters" >&2
      exit 1
    fi

    # Same algorithm as PasswordEncrypter: SHA-512 hex (lowercase) of UTF-8(password + pepper).
    HASH="$(printf '%s' "${PASSWORD}${PEPPER}" | sha512sum | cut -d' ' -f1)"
    # Single quotes are doubled so the e-mail cannot break the SQL literal.
    EMAIL_SQL="${EMAIL//\'/\'\'}"

    SEED="$(cat "$ROOT/seeds/bootstrap-admin.sql")"
    SEED="${SEED//__BOOTSTRAP_ADMIN_EMAIL__/$EMAIL_SQL}"
    SEED="${SEED//__BOOTSTRAP_ADMIN_PASSWORD_HASH__/$HASH}"
    echo "-- bootstrap admin"
    echo "$SEED"
  fi

  echo "COMMIT;"
} > "$OUT"

echo "Wrote $OUT ($(wc -l < "$OUT") lines, bootstrap=$BOOTSTRAP)"
