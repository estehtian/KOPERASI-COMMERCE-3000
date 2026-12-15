#!/usr/bin/env bash
set -Eeuo pipefail
: "${DATABASE_URL:?Set DATABASE_URL for the EXISTING database}"
: "${BACKUP_DIR:?Set BACKUP_DIR to a protected backup directory}"
mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"
stamp="$(date -u +%Y%m%dT%H%M%SZ)"
file="$BACKUP_DIR/koperasi-${stamp}.dump"
pg_dump --format=custom --no-owner --no-acl "$DATABASE_URL" --file "$file"
pg_restore --list "$file" >/dev/null
sha256sum "$file" > "$file.sha256"
chmod 600 "$file" "$file.sha256"
echo "Backup created and archive structure verified: $file"
echo "This is not a restore test. Restore only to a separately provisioned isolated target."
