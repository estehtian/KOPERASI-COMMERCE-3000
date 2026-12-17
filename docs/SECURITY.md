# Security baseline

This repository is a development foundation. Authentication and fixed-role authorization are implemented for the current API surface. Before production:
- Complete rate limiting, password recovery, MFA for privileged roles, and token/session lifecycle hardening.
- Add tenant scoping and RLS as each tenant-owned model and endpoint is implemented; test cross-tenant access for every read and write path.
- Restrict CORS to exact production frontend origins.
- Store secrets in a secret manager; never commit real credentials.
- Enable TLS, secure cookies, CSRF protections where applicable, rate limiting and request size limits.
- Validate and normalize all inputs; log security events without logging passwords, tokens or sensitive personal data.
- Use payment-provider hosted checkout/tokenization; never store raw card data.
- Configure PostgreSQL backups, retention, encryption and restore tests.
- Run dependency and container vulnerability scans before release.
- Define data retention, consent, privacy notice and deletion procedures consistent with applicable Indonesian law.
