# Test plan and release gates

## Unit tests
Price calculation, discounts, unit conversion, stock availability, reservation expiry, tax/fees, journal balancing, SHU rule configuration, state machines, permissions.

## Integration tests
Tenant-scoped CRUD; product/order relationships; checkout transaction; concurrent stock reservation; payment webhook signature/idempotency; returns/refunds; inventory posting; journal posting; supplier receiving; PWA sync.

## Security tests
Anonymous access; role escalation; IDOR; cross-tenant read/write/delete; branch scope; file URL leakage; webhook replay; brute force/rate limits; CSRF/XSS/SQLi; secrets scan; dependency scan; export/report tenant isolation.

## E2E pilot scenarios
1. Cooperative admin creates product.
2. Supplier delivery is received into warehouse.
3. Product becomes visible in public catalog.
4. Customer places order; server validates current price and stock.
5. Payment callback is verified exactly once.
6. Warehouse fulfills and dispatches.
7. Stock movement and journal are created exactly once.
8. Customer receives receipt/order status.
9. Return/refund is approved and posted with audit trail.
10. Cashier closes POS session and reconciles cash.
11. Cooperative B cannot read or mutate Cooperative A data.
12. Backup restores to a clean target and health checks pass.

## Accounting invariants
- Total debit equals total credit for every posted journal.
- Posted journal lines cannot be edited/deleted by ordinary users.
- Every posted sale/purchase/refund has a source document.
- Reconciliation differences are visible, not silently adjusted.

## Performance and reliability
Define pilot load profile with cooperative staff and realistic catalog size. Test p95 latency, error rate, database connections, queue backlog and recovery. Avoid invented universal throughput targets; establish measured SLOs before scale-out.

## Release gates (all mandatory)
- No critical/high unresolved vulnerabilities.
- No cross-tenant leakage in automated and manual tests.
- No duplicate payment/stock posting in retry tests.
- Financial invariants pass.
- Restore drill succeeds.
- Production secrets are not in Git.
- Monitoring, alerting, budget alerts and rollback documented.
- Cooperative pilot owner signs off workflow and training.
