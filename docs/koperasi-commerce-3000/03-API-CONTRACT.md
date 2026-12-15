# API contract (target)
Base path: `/api/v1`. All endpoints require authenticated identity except health and intentionally public catalog endpoints. Responses use JSON; errors have stable `code`, `message`, `request_id` fields. Paginate list endpoints.

## Identity / organization
- `GET /me`
- `GET /cooperatives` (only memberships accessible to current user)
- `POST /cooperatives` (platform onboarding permission only)
- `GET /cooperatives/:id/memberships`
- `POST /cooperatives/:id/memberships`

## Catalog
- `GET /products?q=&category_id=&page=`
- `POST /products`
- `GET /products/:id`
- `PATCH /products/:id`
- `POST /products/:id/publish`
- `POST /products/:id/archive`

## Supplier/procurement
- `GET/POST /suppliers`
- `POST /purchase_orders`
- `POST /purchase_orders/:id/submit`
- `POST /purchase_orders/:id/receive`

## Inventory
- `GET /warehouses`
- `GET /inventory/balances`
- `POST /stock_movements` (authorized adjustment only; reason required)
- `POST /stock_counts`
- `POST /stock_counts/:id/submit`

## Commerce
- `POST /carts/items`
- `PATCH /carts/items/:id`
- `POST /checkout` (requires idempotency key)
- `GET /orders`
- `GET /orders/:id`
- `POST /orders/:id/cancel` (policy + state validation)
- `POST /orders/:id/fulfill`

## Payment
- `POST /payments/intents`
- `POST /webhooks/payments/:provider` (signature validation, replay protection, idempotent)
- `POST /payments/:id/refunds`

## POS
- `POST /pos/cash_sessions`
- `POST /pos/transactions` (idempotent)
- `POST /pos/cash_sessions/:id/close`

## Finance
- `GET /finance/accounts`
- `POST /finance/journal_entries` (draft)
- `POST /finance/journal_entries/:id/post`
- `GET /finance/reports/trial_balance`
- `GET /finance/reports/income_statement`
- `GET /finance/reports/balance_sheet`
- `GET /finance/reports/cash_flow`

## Audit/reporting
- `GET /audit_logs` (restricted, immutable view)
- `GET /reports/operations`
- `GET /platform/aggregates` (approved aggregate-only scope)

## Contract rules
- Never trust tenant id, price, discount, stock, payment status, or role supplied by client.
- Validate state transitions on server.
- Use idempotency keys for checkout, POS sync, payment callbacks, refunds and webhook deliveries.
- Return `409` for stale stock/price conflicts; `422` for invalid domain state; `401/403` for identity/authorization.
- Rate limit login, checkout, OTP and public search.
