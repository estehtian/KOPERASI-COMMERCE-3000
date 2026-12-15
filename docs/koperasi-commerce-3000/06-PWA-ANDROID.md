# Web + Android PWA

## Experience
Responsive marketplace for customers/members; separate role-aware operations area for cashier, warehouse, manager and cooperative admin. Same origin/API where practical. Android users install via browser Add to Home Screen.

## PWA files to add after frontend audit
- `public/manifest.webmanifest`: name, short_name, icons, start_url, scope, display standalone, theme/background colors.
- `public/icons/`: 192x192 and 512x512 icons; maskable variant.
- Service worker via maintained Next-compatible PWA approach selected after checking Next 14 compatibility.
- Offline fallback page.

## Cache policy
Cache static assets and explicitly public catalog data only. Never cache account, member, finance, order, payment, admin, or personally identifiable API responses in shared Cache Storage. Clear user-specific local data on logout.

## Offline behavior
- Allow catalog snapshot and draft cart/order only if clearly labeled stale/offline.
- POS offline queue uses client-generated UUID, device id, cashier session and idempotency key; server validates all items, prices, role, session and stock on sync.
- Offline mode cannot confirm QRIS/payment or guarantee central stock.
- Conflicts go to an exception queue; never silently overwrite server state.

## Acceptance
Installable on supported Android browsers; icons and launch work; HTTPS; offline fallback works; sensitive endpoints are not cached; sync replay is idempotent; logout removes local sensitive data.
