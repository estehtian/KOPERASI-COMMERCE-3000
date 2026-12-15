# Security baseline

This repository is a development foundation. Before production:
- Implement authentication and authorization; current API endpoints are intentionally unauthenticated for local demo only.
- Add tenant scoping to all records and test cross-tenant access denial.
- Restrict CORS to exact production frontend origins.
- Store secrets in a secret manager; never commit real credentials.
- Enable TLS, secure cookies, CSRF protections where applicable, rate limiting and request size limits.
- Validate and normalize all inputs; log security events without logging passwords, tokens or sensitive personal data.
- Use payment-provider hosted checkout/tokenization; never store raw card data.
- Configure PostgreSQL backups, retention, encryption and restore tests.
- Run dependency and container vulnerability scans before release.
- Define data retention, consent, privacy notice and deletion procedures consistent with applicable Indonesian law.
