# Data model and database rules

## Organization & identity
- `cooperatives`: id, code, legal_name, display_name, district, address, status, timezone.
- `branches`: cooperative_id, code, name, address, status.
- `users`: identity record; do not duplicate one person per cooperative unless necessary.
- `memberships`: cooperative_id, user_id, member_number, status, joined_at, ended_at.
- `roles`, `permissions`, `role_permissions`, `user_role_assignments`: scope role assignment to cooperative/branch.

## Catalog & procurement
- `categories`, `products`, `product_variants`, `units`, `product_prices`.
- `suppliers`, `supplier_products`, `purchase_orders`, `purchase_order_items`, `goods_receipts`, `goods_receipt_items`, `supplier_invoices`.

## Inventory
- `warehouses`, `warehouse_locations`, `inventory_balances`, `stock_movements`, `stock_reservations`, `stock_counts`, `stock_count_items`, `lots`.
- Movement ledger is append-only; balance is updated in the same DB transaction. Never set stock directly from client payload.

## Commerce
- `carts`, `cart_items`, `orders`, `order_items`, `order_status_events`, `payments`, `payment_events`, `refunds`, `shipments`, `shipment_events`, `returns`, `return_items`.
- Store immutable price/name/unit snapshots in order items. Use idempotency keys for checkout/payment webhooks.

## POS
- `registers`, `cash_sessions`, `pos_transactions`, `pos_transaction_items`, `cash_movements`, `receipt_sequences`.
- Offline transactions are drafts with UUID/idempotency key until server acceptance; no offline confirmation of online payment.

## Finance
- `chart_of_accounts`, `fiscal_periods`, `journal_entries`, `journal_lines`, `cash_accounts`, `bank_accounts`, `bank_transactions`, `reconciliations`, `expenses`, `receivables`, `payables`.
- Posted journals are immutable; corrections use reversal/adjustment entries.
- Enforce balanced debit/credit at posting boundary and within a database transaction.
- Member savings and lending are separate regulated domains; do not activate lending until legal/licensing review.

## Membership governance
- `member_capital_accounts`, `member_ledger_entries`, `member_meetings`, `member_resolutions`, `shu_allocations`.
- SHU distribution rules are configurable only from approved bylaws/member meeting resolutions; no simplistic automatic formula.

## Platform & audit
- `audit_logs`, `notifications`, `integration_events`, `webhook_deliveries`, `feature_flags`, `platform_settings`.

## Required columns and constraints
Tenant-owned rows: `cooperative_id NOT NULL`; timestamps UTC; money in integer minor units (IDR rupiah integer); quantities decimal with explicit unit; status via constrained enums/check constraints; unique `(cooperative_id, business_code)`; indexes start with `cooperative_id` for tenant-scoped access.

## Data isolation
1. Add cooperative_id with nullable/backfill/validation migration sequence; never add NOT NULL to populated table without a safe backfill.
2. Use composite unique/FKs such as `(cooperative_id, product_id)` where needed to prevent cross-tenant references.
3. Enable PostgreSQL RLS after verifying connection pool tenant context is set/reset safely for every request/transaction.
4. Default deny. Test SELECT/INSERT/UPDATE/DELETE, background jobs, exports, attachments and admin paths.
5. Do not use a shared database role with `BYPASSRLS` for normal application queries.

## Migration safety
- Inspect current schema and data before migration.
- Backup and test restore.
- Add columns/tables first; backfill in batches; validate; then add constraints.
- Never drop/rename production columns in the same release that stops using them.
