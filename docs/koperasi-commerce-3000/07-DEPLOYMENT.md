# Deployment — cost-conscious Cloud Run

## Environments
- Local: existing Docker Compose PostgreSQL and existing development database; preserve data.
- CI: ephemeral test database; never use production secrets/data.
- Staging: separate environment configuration and test data; same schema/migration path.
- Production: one approved PostgreSQL instance for the platform, with tenant isolation; do not create one DB per cooperative.

## Cloud components
- GitHub private repository.
- GitHub Actions for lint/test/security checks.
- Cloud Run frontend and API services (or one service only if the audited app structure supports it cleanly).
- Managed PostgreSQL (e.g. Cloud SQL) only after cost/region/billing approval.
- Secret Manager for database and provider credentials.
- Cloud Storage for persistent files.
- Cloud Logging/Monitoring, budget alerts, backups and restore test.

## Release flow
Feature branch -> PR -> CI -> review -> staging deploy -> smoke/E2E/security checks -> approved production release -> monitor -> rollback plan.

## Cloud Run requirements
Bind to `0.0.0.0:$PORT`; no persistent local filesystem; graceful shutdown; health/readiness endpoint; bounded DB connection pool; database connection budget sized to Cloud Run max instances; secrets injected from Secret Manager; least-privilege service account.

## Cost controls
Start with one pilot, low max instances, request-based scaling, conservative DB sizing, image compression, log retention, budget alerts, and no always-on AI. Check current prices and free-tier eligibility for selected region before provisioning. Cloud SQL/storage/network/payment fees may still apply.

## Database safety
Before first production migration: backup, restore rehearsal, schema diff, migration dry run, maintenance window if required, post-migration validation. Never point staging at production DB. Never run destructive seed/reset tasks in production.
