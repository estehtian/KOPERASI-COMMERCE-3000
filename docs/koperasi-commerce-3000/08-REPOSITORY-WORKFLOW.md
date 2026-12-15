# GitHub repository workflow

## Proposed repository
`KOPERASI-COMMERCE-3000` (repository creation only after owner confirms target organization/account and existing repositories are checked). Until then, continue in the existing FUTURE CORE working copy/branch.

## Branch policy
- Protect `main`; no direct commits.
- `develop` for integration only if team workflow needs it; otherwise short-lived `feature/*` branches + PR to protected `main`.
- Require CI checks, review, no force-push, no secret files.
- Tag releases and keep changelog.

## First commands (run only after verifying current working directory and git status)
```cmd
git status --short --branch
git remote -v
git branch --show-current
```
Do not initialize another repository if `.git` already exists. Do not overwrite existing remotes. Back up current work before changing branch.

## PR checklist
- Scope and migration reviewed.
- Tenant authorization and cross-tenant tests included.
- No secrets or customer data.
- Unit/integration/E2E tests pass.
- Accessibility and responsive review.
- Rollback and data migration plan documented.
- Docs updated.
