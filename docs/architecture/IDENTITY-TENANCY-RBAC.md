# Identity, cooperative tenancy and RBAC foundation

## Tenant selection

Authenticated requests select a cooperative using `X-Cooperative-Id`. This value is only a selector, never proof of access. The API verifies an active membership for the authenticated user and an active cooperative on every request. Business controllers query through the verified cooperative association.

## Roles

- owner: cooperative ownership and all cooperative administration
- admin: cooperative administration and member/catalog management
- manager: catalog and operational management
- cashier: POS operations
- warehouse: warehouse operations (fine-grained inventory policies are a follow-up)
- auditor: read-only finance/audit access (endpoint-specific policy required)
- staff: default limited role

Role helper methods are a starting point, not a complete permission matrix. Every new controller action must explicitly authorize its action and tenant scope. Never rely on frontend menu visibility.

## Session security

Login creates a random opaque bearer token; only its SHA-256 digest is stored. Tokens expire after 12 hours and logout revokes the current token. Passwords use Rails has_secure_password (bcrypt). Rate limiting, password reset, MFA, device management, and refresh-token rotation remain required before production.

## Legacy product records

The cooperative_id column is initially nullable to avoid inventing ownership for existing product rows. Tenant-scoped product endpoints exclude unassigned legacy rows. An owner must approve a mapping plan before legacy records are assigned. Do not bulk-assign them to the first cooperative by default.

## Database defense in depth

The first implementation layer is application-level membership verification and tenant-scoped queries. PostgreSQL Row Level Security is not enabled in this slice. Add RLS only after connection-pool tenant context, background jobs, migrations, and bypass roles are designed and tested.
