#!/usr/bin/env bash
set -Eeuo pipefail
: "${BACKUP_FILE:?Set BACKUP_FILE to a verified custom-format dump}"
: "${SOURCE_DATABASE_URL:?Set SOURCE_DATABASE_URL to the live source URL for comparison}"
: "${RESTORE_TEST_DATABASE_URL:?Set RESTORE_TEST_DATABASE_URL to an ISOLATED disposable database}"
if [[ "$RESTORE_TEST_DATABASE_URL" == "$SOURCE_DATABASE_URL" ]]; then
  echo "Refusing to restore into the source database." >&2
  exit 2
fi
case "$RESTORE_TEST_DATABASE_URL" in
  *production*|*prod*) echo "Refusing a target URL that appears production-like." >&2; exit 2 ;;
esac
if [[ "${ALLOW_DESTRUCTIVE_RESTORE_TEST:-}" != "YES_I_CONFIRMED_ISOLATED_TARGET" ]]; then
  echo "Set ALLOW_DESTRUCTIVE_RESTORE_TEST=YES_I_CONFIRMED_ISOLATED_TARGET only after verifying this is a disposable isolated database." >&2
  exit 2
fi
pg_restore --clean --if-exists --no-owner --no-acl --dbname "$RESTORE_TEST_DATABASE_URL" "$BACKUP_FILE"
psql "$RESTORE_TEST_DATABASE_URL" -v ON_ERROR_STOP=1 -c "SELECT current_database(), COUNT(*) AS products FROM products;"
echo "Restore command completed. Perform application-level validation before declaring recovery successful."
