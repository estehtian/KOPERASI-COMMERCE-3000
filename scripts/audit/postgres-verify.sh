#!/usr/bin/env bash
set -Eeuo pipefail
: "${DATABASE_URL:?Set DATABASE_URL for the existing application database}"
echo "PostgreSQL connection identity (no credentials are printed):"
psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -P pager=off -c "SELECT current_database() AS database_name, current_user AS database_role, COALESCE(inet_server_addr()::text, 'local/socket') AS server_address, inet_server_port() AS server_port, current_setting('server_version') AS server_version;"
echo
echo "Application migration tracking:"
psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -P pager=off -c "SELECT to_regclass('public.schema_migrations') AS schema_migrations_table;"
if psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -Atqc "SELECT to_regclass('public.schema_migrations') IS NOT NULL"; then
  has_migrations="$(psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -Atqc "SELECT to_regclass('public.schema_migrations') IS NOT NULL")"
  if [[ "$has_migrations" == "t" ]]; then
    psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -P pager=off -c "SELECT version FROM schema_migrations ORDER BY version;"
  fi
fi
echo
echo "Public application tables:"
psql "$DATABASE_URL" -X -v ON_ERROR_STOP=1 -P pager=off -c "SELECT tablename FROM pg_tables WHERE schemaname = 'public' ORDER BY tablename;"
echo
echo "Verification is read-only. Confirm this identity matches the database used by the running application before backup or migration."
