#!/bin/sh
# Local test seed for docker compose. It is never applied to the cluster.
#
# Runs in the PostgreSQL init directory of the local image (see Dockerfile), after the migrations
# (the file name zz-local-seed.sh sorts after V*.sql). It reads the SQL copied into the image:
#   /db-seed/local/test-data.sql          test records (employees, orders, stock...)
#   /db-seed/seeds/bootstrap-admin.sql    the first administrator
#
# Environment (throwaway values set in the API's docker-compose.yml, never secrets):
#   POSTGRES_USER, POSTGRES_DB  database user and name (set by the PostgreSQL image)
#   LOCAL_SEED_PEPPER           same value as the API Settings__Password__AdditionalKey
#   LOCAL_SEED_TEST_PASSWORD    password of the test employees
#   LOCAL_SEED_ADMIN_EMAIL      e-mail of the local administrator
#   LOCAL_SEED_ADMIN_PASSWORD   password of the local administrator
set -eu

: "${POSTGRES_USER:?POSTGRES_USER is required}"
: "${POSTGRES_DB:?POSTGRES_DB is required}"
: "${LOCAL_SEED_PEPPER:?LOCAL_SEED_PEPPER is required}"
: "${LOCAL_SEED_TEST_PASSWORD:?LOCAL_SEED_TEST_PASSWORD is required}"
: "${LOCAL_SEED_ADMIN_EMAIL:?LOCAL_SEED_ADMIN_EMAIL is required}"
: "${LOCAL_SEED_ADMIN_PASSWORD:?LOCAL_SEED_ADMIN_PASSWORD is required}"

# Same algorithm as PasswordEncrypter: SHA-512 hex (lowercase) of UTF-8(password + pepper).
hash_password() {
  printf '%s' "$1${LOCAL_SEED_PEPPER}" | sha512sum | cut -d' ' -f1
}

# Idempotent: compose runs this service on every `up`, and the seed must not run twice on the same database.
ALREADY_SEEDED="$(psql -tAc "select count(*) from employees" --username "$POSTGRES_USER" --dbname "$POSTGRES_DB")"
if [ "$ALREADY_SEEDED" != "0" ]; then
  echo "local seed skipped: the database already has employees (reset with docker compose down)"
  exit 0
fi

TEST_HASH="$(hash_password "$LOCAL_SEED_TEST_PASSWORD")"
ADMIN_HASH="$(hash_password "$LOCAL_SEED_ADMIN_PASSWORD")"
# Single quotes are doubled so the e-mail cannot break the SQL literal.
ADMIN_EMAIL_SQL="$(printf '%s' "$LOCAL_SEED_ADMIN_EMAIL" | sed "s/'/''/g")"

{
  sed "s/__TEST_DATA_PASSWORD_HASH__/$TEST_HASH/g" /db-seed/local/test-data.sql
  sed \
    -e "s/__BOOTSTRAP_ADMIN_EMAIL__/$ADMIN_EMAIL_SQL/" \
    -e "s/__BOOTSTRAP_ADMIN_PASSWORD_HASH__/$ADMIN_HASH/" \
    /db-seed/seeds/bootstrap-admin.sql
} | psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB"

echo "local seed applied"
