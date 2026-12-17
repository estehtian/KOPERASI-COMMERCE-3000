# Identity, cooperative tenancy and RBAC foundation

## Tenant selection

Authenticated requests select a cooperative using `X-Cooperative-Id`. This value is only a selector, never proof of access. The API verifies an active membership for the authenticated user and an active cooperative on every request. Business controllers query through the verified cooperative association. Tenant context is then set transaction-locally as `app.current_cooperative_id`; the transaction is cleared before the connection returns to the pool.

## Roles

The backend `CooperativePolicy` is the authoritative fixed permission matrix:

| Role | Current permissions |
| --- | --- |
| owner | All permissions defined in the backend matrix |
| admin | All currently defined cooperative permissions |
| manager | Dashboard, catalog read/manage, inventory, POS and reports |
| cashier | Dashboard, catalog read and POS |
| warehouse | Dashboard, catalog read and inventory |
| auditor | Dashboard, catalog read, finance read, audit and reports |
| staff | Catalog read |

Product reads require `catalog_read`; product creation, update and deletion require `catalog_manage`. Dashboard requires `dashboard_read`. The matrix already defines permissions for future modules, but grants no access to routes that do not yet exist. Every new controller action must explicitly authorize its permission and tenant scope. Never rely on frontend menu visibility.

## Database row security

The `products` table uses PostgreSQL RLS with both `USING` and `WITH CHECK`, forced for table owners as well as ordinary roles. A request sets the tenant GUC only after membership verification, inside the request transaction. Missing/empty context sees no product rows and cannot insert or modify them. The context is cleared before commit so pooled connections cannot carry a previous cooperative into the next request.

The runtime application database role must be separate from the migration/table-owner role, must not be a PostgreSQL superuser or have `BYPASSRLS`, and should not own tenant tables. RLS is defense in depth, not a substitute for application membership checks; code with arbitrary SQL execution could set a custom GUC. Apply the same transaction wrapper and policy when adding tenant-owned tables. Do not assign legacy products whose `cooperative_id` is null without an approved mapping.

## Session security

Login creates a random opaque bearer token; only its SHA-256 digest is stored. Tokens expire after 12 hours and logout revokes the current token. Passwords use Rails has_secure_password (bcrypt). Rate limiting, password reset, MFA, device management, and refresh-token rotation remain required before production.

## Scope and rollout

RLS currently covers the only implemented tenant-owned table, `products`; dashboard queries inherit that scope. Identity and membership tables remain global identity/authorization records. Other roadmap modules are placeholders and must add cooperative ownership, policy checks, tenant-scoped queries, and RLS together when implemented. The migration does not backfill nullable legacy rows. Validate migrations and backups against a non-production database before production rollout.
