# Roadmap and completion gates

## Included in this starter
- Rails API skeleton, health endpoint, product CRUD, dashboard summary.
- PostgreSQL schema and seed data.
- Next.js Indonesian dashboard shell.
- Docker Compose database and container build definitions.

## Next implementation milestones
1. Authentication: email/password, password reset, session/token lifecycle, MFA option.
2. Authorization: owner/admin/staff/customer roles and policy tests.
3. Multi-business tenancy: business/workspace ownership on every business record; isolation tests.
4. Product management UI: create/edit/archive/search and validation.
5. Sales: orders, order items, payment status, refunds, inventory transaction ledger.
6. Finance: immutable journal entries, reconciliation, export and audit log.
7. CRM: contacts, consent, communication history.
8. Reporting: date ranges, CSV/XLSX/PDF exports.
9. Integrations: payment provider sandbox first; Gemini behind server-side secret and quotas.
10. Production hardening: rate limits, security headers, monitoring, backup/restore drills, load tests.

## Release gate
Do not claim production-ready until all critical user journeys pass automated and manual tests, tenant isolation is verified, secrets are managed outside source control, backups restore successfully, and payment/tax integrations have been reviewed.
