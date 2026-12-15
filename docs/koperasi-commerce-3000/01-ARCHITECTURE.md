# Architecture

## Pilihan
Gunakan modular monolith: satu Rails API, satu Next.js PWA, satu PostgreSQL. Pisahkan modul melalui namespace, service objects, policies, dan batas domain; jangan pecah menjadi microservices pada tahap pilot.

## Komponen
- Web/PWA: Next.js App Router, TypeScript, responsive UI.
- API: Rails JSON API, version prefix `/api/v1`.
- Identity: autentikasi server-side; session/JWT yang aman dipilih setelah audit dependency dan threat model.
- Authorization: RBAC + policy per resource + cooperative scope.
- Database: PostgreSQL, tenant key `cooperative_id`, foreign-key komposit, RLS sebagai pertahanan tambahan.
- Storage: object storage privat untuk dokumen dan foto; jangan simpan file permanen di disk Cloud Run.
- Jobs: Active Job untuk email/notifikasi dan proses asinkron; gunakan adapter sederhana saat pilot.
- Integrasi: adapter pembayaran/PJP, kurir, WhatsApp/email, AI. Jangan ikat domain bisnis ke vendor.

## Domain modules
1. Identity & Organization
2. Catalog & Pricing
3. Procurement & Supplier
4. Inventory & Warehouse
5. Cart & Order
6. Payment & Refund
7. POS & Cashier
8. Delivery & Fulfillment
9. Accounting & Reconciliation
10. Membership & Cooperative Governance
11. Reporting & Audit
12. Platform Operations

## Request flow
Browser/PWA -> HTTPS -> Rails API -> authentication -> tenant resolver -> authorization policy -> service object -> PostgreSQL transaction -> audit event -> response.

## Tenant context
Tenant berasal dari keanggotaan/otorisasi pengguna yang diverifikasi server, bukan dari `cooperative_id` bebas yang dikirim browser. Setiap query tenant-scoped wajib melewati scope/policy. Super-admin platform tidak otomatis memiliki hak membaca buku besar koperasi.

## Cross-cooperative commerce
Produk hanya tampil lintas koperasi jika pemilik mengaktifkan publikasi. Pesanan lintas koperasi mencatat koperasi penjual dan pembeli secara eksplisit; stok, invoice, pembayaran, dan jurnal tetap dimiliki entitas masing-masing. Jangan menggabungkan buku besar antar koperasi.
