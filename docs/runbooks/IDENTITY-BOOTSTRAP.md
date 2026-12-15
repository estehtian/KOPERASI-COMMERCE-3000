# Bootstrap the first cooperative owner

Run only after the identity/tenancy migration has been reviewed and applied to a verified non-production database or an approved production maintenance window.

Set the following variables in a secure shell or secret-injection mechanism. Do not commit them or place a real password in a command history:

- BOOTSTRAP_COOPERATIVE_NAME
- BOOTSTRAP_COOPERATIVE_SLUG
- BOOTSTRAP_OWNER_EMAIL
- BOOTSTRAP_OWNER_NAME
- BOOTSTRAP_OWNER_PASSWORD (minimum 12 characters)

Then run:

```sh
cd backend
RAILS_ENV=production bin/rails identity:bootstrap_owner
```

The task refuses to run if any user already exists. After success, remove the bootstrap variables immediately. Create additional users through an authorized, audited administrative workflow; public self-registration is not enabled.
