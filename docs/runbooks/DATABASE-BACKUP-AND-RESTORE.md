# Database verification, backup and restore drill

## Safety boundary

This runbook does not assume the database name, host, project, Cloud resource, or local Docker volume. Identify the database currently used by the running application first. Never point the restore drill at production. Never create a second production database as a workaround.

## 1. Verify the existing PostgreSQL connection

From the existing backend runtime/environment, inspect the effective Rails database configuration without printing credentials:

```sh
cd backend
RAILS_ENV=development bin/rails runner 'c = ActiveRecord::Base.connection_db_config; puts({adapter: c.adapter, database: c.database, host: c.host, port: c.configuration_hash[:port]}.inspect)'
```

Then check connectivity and schema state:

```sh
RAILS_ENV=development bin/rails db:version
RAILS_ENV=development bin/rails runner 'puts ActiveRecord::Base.connection.select_value("SELECT current_database()")'
```

Do not paste DATABASE_URL, passwords, connection strings, or secrets into tickets or chat. Confirm whether the target is local Docker PostgreSQL, a managed instance, or another existing service. Check existing backups and retention before proceeding.

## 2. Create a protected backup

Use the existing database URL and a protected directory with restricted access. Run `scripts/backup/postgres-backup.sh` in a trusted shell with `DATABASE_URL` and `BACKUP_DIR` set. The script creates a custom-format dump, verifies the archive can be listed, and writes a SHA-256 checksum.

A successful dump is not proof that recovery works.

## 3. Restore drill on an isolated target

Provision or use an already-approved disposable PostgreSQL database that is isolated from production and has no production credentials or network route. Set `BACKUP_FILE`, `RESTORE_TEST_DATABASE_URL`, and the explicit confirmation variable required by `scripts/restore/postgres-restore-drill.sh`.

The restore script uses `pg_restore --clean`; it will replace objects in the target database. Never use it against the live database. After restore, run Rails health checks, inspect expected tables and row counts, and test representative read paths. Record duration, dump checksum, database engine version, and any errors.

## 4. Before migrations

- Confirm a restorable backup exists and the restore drill passed.
- Review migration SQL and estimate locks/downtime.
- Test migration against a restored copy, never the only live database.
- Define rollback/forward-fix steps and maintenance window.
- Keep the existing database endpoint and credentials; do not create duplicate production resources.

## Current repository-specific note

The existing starter migration creates products only. The new identity/tenancy migration is additive, leaves legacy products with a null cooperative_id, and does not assign those records to an invented cooperative. Legacy rows must be reviewed and explicitly assigned by an authorized operator before tenant-scoped product access is enabled. Do not run this migration on a live database until the backup/restore gate and data ownership decision are complete.
