# Security baseline — release blocker

## Identity
- Password hashing using maintained framework defaults; MFA for privileged roles where feasible.
- Secure, HttpOnly, SameSite cookies if cookie sessions are used; CSRF protection.
- Short-lived access tokens and rotation/revocation if token auth is used.
- Account recovery must not reveal whether an email/phone exists.

## Authorization and tenant isolation
- Server-side policy checks for every object/action.
- Tenant context resolved from verified membership.
- Database constraints and RLS as defense in depth.
- Explicitly test cross-tenant IDOR for every endpoint, export, file, job and webhook.

## Application/API
- HTTPS only; strict CORS allowlist; security headers; request size limits.
- Parameterized queries; strong params; output encoding; CSRF/XSS protections.
- Rate limit authentication, search, checkout, upload and webhook routes.
- Validate uploaded file type/size; private storage; malware scanning where available.
- Webhook signature validation, timestamp tolerance, replay protection and idempotency.

## Secrets
- `.env` only for local development; never commit real secrets.
- Production secrets in Secret Manager; least-privilege service accounts.
- Rotate credentials; redact secrets and personal data from logs.

## Audit
Log actor, tenant, action, target, timestamp, request id, result and reason for sensitive changes. Do not log passwords, tokens, full payment credentials or unnecessary identity data. Audit log append-only to application roles.

## Data protection
Data inventory, purpose/retention schedule, privacy notice, access/correction/deletion workflow where legally applicable, breach response plan, vendor processing review, encryption in transit and at rest.

## Release blockers
Any critical/high exploitable vulnerability, tenant data leak, unverified payment webhook, unbalanced ledger, untested restore, exposed secret, or ability to alter posted financial records blocks production release.
