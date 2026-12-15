# Database verification, backup and restore drill

## Safety boundary

This runbook does not assume the database name, host, project, Cloud resource, or local Docker volume. Identify the database currently used by the running application first. Never point the restore drill at production. Never create a second production database as a workaround.

## 1. Verify the existing PostgreSQL connection

Run from Bash or Git Bash in a trusted environment. Securely enter the existing application's connection URL without echoing it or placing it in shell history:

```sh
read -rsp "Existing DATABASE_URL: " DATABASE_URL; echo
export DATABASE_URL
bash scripts/audit/postgres-verify.sh
unset DATABASE_URL
```

The script prints database identity, server version, migration versions, and public table names. It does not print the connection string. On the backend runtime, also inspect the effective Rails configuration without printing credentials:

```sh
cd backend
RAILS_ENV=development bin/rails runner 'c = ActiveRecord::Base.connection_db_config; puts({adapter: c.adapter, database: c.database, host: c.host, port: c.configuration_hash[:port]}.inspect)'
RAILS_ENV=development bin/rails db:version
```

Confirm whether the target is local Docker PostgreSQL, a managed instance, or another existing service. Check existing backups and retention before proceeding. Do not share DATABASE_URL, passwords, or secrets in tickets or chat.

## 2. Create a protected backup

Use the same verified database URL and a protected directory with restricted access. Securely enter the URL, set the backup directory, and run the script:

```sh
read -rsp "Existing DATABASE_URL: " DATABASE_URL; echo
export DATABASE_URL
export BACKUP_DIR="$HOME/koperasi-secure-backups"
bash scripts/backup/postgres-backup.sh
unset DATABASE_URL
```

The script creates a custom-format dump, verifies the archive can be listed, and writes a SHA-256 checksum. Restrict access to the backup directory and copy the backup to an approved encrypted storage location.

A successful dump is not proof that recovery works.

## 3. Restore drill on an isolated target

Use a disposable PostgreSQL database whose name begins with `restore_test_` and which is isolated from production. Set `SOURCE_DATABASE_URL` to the live source only for identity comparison, `RESTORE_TEST_DATABASE_URL` to the disposable target, `BACKUP_FILE` to the dump, and the explicit confirmation variable required by the restore script.

The restore script refuses a target whose database name does not begin with `restore_test_`, refuses a target with the same server/database identity as the source, and uses `pg_restore --clean`. It will replace objects in the target database. Never use it against the live database. After restore, run Rails health checks, inspect expected tables and row counts, and test representative read paths. Record duration, dump checksum, database engine version, and any errors.

## 4. Before migrations

- Confirm a restorable backup exists and the restore drill passed.
- Review migration SQL and estimate locks/downtime.
- Test migration against a restored copy, never the only live database.
- Define rollback/forward-fix steps and maintenance window.
- Keep the existing database endpoint and credentials; do not create duplicate production resources.

## Current repository-specific note

The existing starter migration creates products only. The new identity/tenancy migration is additive, leaves legacy products with a null cooperative_id, and does not assign those records to an invented cooperative. Tenant-scoped product endpoints exclude unassigned legacy rows. Legacy rows must be reviewed and explicitly assigned by an authorized operator before tenant-scoped product access is enabled. Do not run this migration on a live database until the backup/restore gate and data ownership decision are complete.
