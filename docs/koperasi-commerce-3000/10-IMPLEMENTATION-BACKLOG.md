# Implementation backlog

## Sprint 0 — baseline audit (no destructive changes)
- [ ] Inventory repository files, dependencies and current git state.
- [ ] Inspect Rails routes/models/migrations/controllers/tests.
- [ ] Inspect Next.js routes/components/build config.
- [ ] Inspect Docker and PostgreSQL DB/schema/data counts.
- [ ] Verify existing database name/volume; do not create another.
- [ ] Back up code and DB; test restore.
- [ ] Record baseline tests and screenshots/logs.

## Sprint 1 — organization and security foundation
- [ ] Authentication and account recovery.
- [ ] Cooperative and branch entities.
- [ ] Membership and invitation.
- [ ] RBAC and policy tests.
- [ ] Tenant resolver and tenant-scoped base query.
- [ ] RLS/composite constraints after migration review.
- [ ] Audit events.

## Sprint 2 — catalog and inventory
- [ ] Categories, products, variants, units, prices.
- [ ] Suppliers and supplier products.
- [ ] Warehouses and receiving.
- [ ] Stock movement ledger, reservations, stock count.
- [ ] Concurrency and tenant isolation tests.

## Sprint 3 — commerce and POS
- [ ] Cart and checkout.
- [ ] Orders, order items and state history.
- [ ] Idempotent payments and verified provider webhook.
- [ ] Fulfillment, shipment and returns.
- [ ] POS cash session and receipt.
- [ ] Offline draft queue and conflict handling.

## Sprint 4 — finance and reporting
- [ ] Chart of accounts and fiscal periods.
- [ ] Journal posting/reversal and balance invariant.
- [ ] Cash/bank, payables, receivables and reconciliation.
- [ ] Operational and financial reports.
- [ ] Membership ledger and approved SHU configuration.

## Sprint 5 — PWA and pilot
- [ ] Manifest/icons/service worker/offline fallback.
- [ ] Cache privacy tests.
- [ ] Android install and device testing.
- [ ] Staff training and data import validation.
- [ ] Pilot acceptance and support runbook.

## Sprint 6 — district expansion
- [ ] Cooperative onboarding workflow.
- [ ] Public cross-cooperative catalog.
- [ ] Inter-cooperative orders and settlement documents.
- [ ] Aggregate district dashboard with privacy controls.
- [ ] Capacity, cost and support review before onboarding wave.
