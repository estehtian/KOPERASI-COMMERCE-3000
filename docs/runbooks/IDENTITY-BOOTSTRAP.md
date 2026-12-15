# Bootstrap the first cooperative owner

## Required order

1. Verify the existing PostgreSQL database and connection identity using `scripts/audit/postgres-verify.sh`.
2. Create a backup and complete the isolated restore drill using `docs/runbooks/DATABASE-BACKUP-AND-RESTORE.md`.
3. Review migration `backend/db/migrate/20261215000000_create_identity_and_tenancy.rb` and test it against the restored copy.
4. Only after the backup/restore gate and data-owner approval, apply the migration to the intended environment.
5. Create the first cooperative owner using the task below.
6. Configure `API_BASE_URL` in the Next.js server runtime. The frontend uses HttpOnly cookies and proxies authenticated requests through Next.js route handlers.
7. Review legacy products with a null `cooperative_id`; do not assign them to a tenant without an approved ownership mapping.

## Apply migration

Run only against the verified target after the backup gate. Do not run on a production database just to see whether it works.

```sh
cd backend
RAILS_ENV=production bin/rails db:migrate
```

For a test or restored copy, use the appropriate Rails environment and its isolated database URL. The backend Docker container no longer runs migrations automatically at web-instance startup; migrations are a controlled release step to avoid concurrent instance migration races.

## Bootstrap the first cooperative owner

Run only after the identity/tenancy migration has been reviewed and applied to a verified non-production database or an approved production maintenance window.

Set the following variables in a secure shell or secret-injection mechanism. Do not commit them or place a real password in a command history:

- BOOTSTRAP_COOPERATIVE_NAME
- BOOTSTRAP_COOPERATIVE_SLUG
- BOOTSTRAP_OWNER_EMAIL
- BOOTSTRAP_OWNER_NAME
- BOOTSTRAP_OWNER_PASSWORD (minimum 12 characters)

Then run:

```sh
cd backend
RAILS_ENV=production bin/rails identity:bootstrap_owner
```

The task refuses to run if any user already exists. After success, remove the bootstrap variables immediately. Create additional users through an authorized, audited administrative workflow; public self-registration is not enabled.

## Demo seed data

Demo products now require an existing cooperative. Set `SEED_COOPERATIVE_SLUG` to that cooperative's slug before running `bin/rails db:seed`. The seed task will not silently create a tenant or put products into the legacy null-tenant scope.
