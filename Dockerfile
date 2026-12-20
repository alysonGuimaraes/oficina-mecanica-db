# Local database image for the docker compose of oficina-mecanica-api.
#
# It starts PostgreSQL with the schema (migrations) and the local test data already applied on the first start.
# This image is for local testing only: it contains throwaway test data and must never be pushed to a registry
# used by the cluster. Production does not use this file: it applies scripts/build-import.sh, which reads only
# migrations/, users/ and seeds/bootstrap-admin.sql.
FROM postgres:15

# The init scripts run in alphabetical order: migrations (V*.sql) first, then the local seed (zz-*).
COPY migrations/ /docker-entrypoint-initdb.d/
COPY local/local-seed.sh /docker-entrypoint-initdb.d/zz-local-seed.sh

# Read by the seed script (see local/local-seed.sh).
COPY local/test-data.sql /db-seed/local/test-data.sql
COPY seeds/bootstrap-admin.sql /db-seed/seeds/bootstrap-admin.sql
