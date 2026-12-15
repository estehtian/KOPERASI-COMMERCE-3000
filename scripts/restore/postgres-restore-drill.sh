#!/usr/bin/env bash
set -Eeuo pipefail
: "${BACKUP_FILE:?Set BACKUP_FILE to a verified custom-format dump}"
: "${SOURCE_DATABASE_URL:?Set SOURCE_DATABASE_URL to the live source URL for identity comparison}"
: "${RESTORE_TEST_DATABASE_URL:?Set RESTORE_TEST_DATABASE_URL to an isolated disposable database}"
target_name="$(psql "$RESTORE_TEST_DATABASE_URL" -X -v ON_ERROR_STOP=1 -Atqc "SELECT current_database()")"
if [[ ! "$target_name" =~ ^restore_test_[a-zA-Z0-9_]+$ ]]; then
  echo "Refusing target database '$target_name'. Its name must begin with restore_test_." >&2
  exit 2
fi
source_identity="$(psql "$SOURCE_DATABASE_URL" -X -v ON_ERROR_STOP=1 -Atqc "SELECT COALESCE(inet_server_addr()::text, 'local') || ':' || COALESCE(inet_server_port()::text, '') || '/' || current_database()")"
target_identity="$(psql "$RESTORE_TEST_DATABASE_URL" -X -v ON_ERROR_STOP=1 -Atqc "SELECT COALESCE(inet_server_addr()::text, 'local') || ':' || COALESCE(inet_server_port()::text, '') || '/' || current_database()")"
if [[ "$target_identity" == "$source_identity" ]]; then
  echo "Refusing to restore into the source database." >&2
  exit 2
fi
if [[ "${ALLOW_DESTRUCTIVE_RESTORE_TEST:-}" != "YES_I_CONFIRMED_ISOLATED_TARGET" ]]; then
  echo "Set ALLOW_DESTRUCTIVE_RESTORE_TEST=YES_I_CONFIRMED_ISOLATED_TARGET only after verifying this is a disposable isolated target." >&2
  exit 2
fi
pg_restore --clean --if-exists --no-owner --no-acl --dbname "$RESTORE_TEST_DATABASE_URL" "$BACKUP_FILE"
psql "$RESTORE_TEST_DATABASE_URL" -v ON_ERROR_STOP=1 -c "SELECT current_database(), COUNT(*) AS products FROM products;"
echo "Restore command completed. Perform application-level validation before declaring recovery successful."
