# Struktur Lengkap KOPERASI COMMERCE 3000

Dokumen ini adalah peta struktur target repository. Folder tambahan dibuat secara additive.
File starter yang sudah ada tetap dipertahankan. Folder kosong berisi `.gitkeep` dan
belum berarti modul tersebut sudah memiliki implementasi atau siap produksi.

## Struktur utama

```text
KOPERASI-COMMERCE-3000/
├── .github/
│   ├── workflows/                 # CI: lint, test, security scan, build
│   └── ISSUE_TEMPLATE/
├── backend/                       # Rails JSON API (modular monolith)
│   ├── app/
│   │   ├── controllers/api/v1/    # Endpoint per domain
│   │   ├── models/                # Model dan relasi database
│   │   ├── policies/              # RBAC dan otorisasi tenant
│   │   ├── services/              # Use-case/transaksi bisnis
│   │   ├── queries/               # Query terstruktur
│   │   ├── serializers/           # Bentuk respons API
│   │   ├── validators/            # Validasi domain
│   │   ├── jobs/                  # Pekerjaan latar belakang
│   │   └── mailers/
│   ├── config/                    # Routes, DB, environment
│   ├── db/
│   │   ├── migrate/               # Migrasi bertahap per domain
│   │   └── seeds.rb
│   ├── spec/                      # Test model, request, policy, service
│   └── test/                      # Test starter yang sudah ada
├── frontend/                      # Next.js PWA
│   ├── app/
│   │   ├── (public)/              # Landing, katalog publik
│   │   ├── (auth)/                # Login, registrasi, pemulihan
│   │   └── (workspace)/           # Area aplikasi setelah login
│   ├── components/                # UI, layout, form, tabel
│   ├── features/                  # Fitur berdasarkan domain
│   ├── hooks/
│   ├── lib/                       # API client, auth, permission, offline
│   ├── public/                    # Manifest, ikon, aset
│   ├── tests/                     # Unit, integration, E2E
│   └── types/
├── infra/
│   ├── docker/
│   ├── cloud-run/
│   ├── secret-manager/
│   ├── storage/
│   ├── monitoring/
│   └── backup/
├── scripts/
│   ├── audit/
│   ├── backup/
│   ├── restore/
│   ├── quality/
│   └── release/
├── docs/
│   ├── architecture/
│   ├── api/
│   ├── database/
│   ├── security/
│   ├── operations/
│   ├── user-guides/
│   ├── adr/
│   └── runbooks/
├── tests/
│   ├── contract/
│   ├── security/
│   └── acceptance/
├── docker-compose.yml
├── .env.example
├── README.md
└── ORIGINAL-SOURCE-PRESERVATION-MANIFEST.json
```

## Batas domain aplikasi

| Domain | Fungsi |
|---|---|
| Identity & Access | akun, sesi, peran, izin, keanggotaan koperasi |
| Organization | koperasi, cabang, unit usaha, wilayah |
| Member | data anggota, status, persetujuan, riwayat |
| Catalog & Pricing | produk, kategori, satuan, harga, promosi |
| Supplier & Procurement | pemasok, permintaan, pesanan pembelian, penerimaan |
| Inventory | gudang, stok, mutasi, stok opname, batch |
| Cart & Orders | keranjang, pesanan, status dan pembatalan |
| Payments | pembayaran, verifikasi, refund, webhook idempoten |
| POS | kasir, shift, transaksi toko, tutup kas |
| Logistics | pengiriman, kurir, pelacakan, bukti serah-terima |
| Accounting | jurnal double-entry, buku besar, rekonsiliasi |
| Reports | laporan operasional dan agregat wilayah |
| Audit | jejak perubahan dan aktivitas keamanan |

## Aturan struktur dan keamanan

1. `cooperative_id` pada data milik koperasi wajib ditetapkan dari keanggotaan yang
   diverifikasi server; jangan mempercayai ID tenant dari browser.
2. Otorisasi diterapkan di API melalui policy/service, bukan hanya menyembunyikan menu UI.
3. PostgreSQL RLS menjadi lapisan pertahanan tambahan setelah tenant scoping diuji.
4. Jurnal yang sudah diposting tidak diedit/hapus; koreksi melalui reversal/adjustment.
5. Webhook pembayaran harus memverifikasi signature, idempotency, dan status dari PJP.
6. Cache offline hanya untuk aset publik; jangan cache data anggota, keuangan, pesanan,
   pembayaran, atau panel admin.
7. Migrasi database harus diuji terhadap backup salinan dan rencana rollback.
8. Satu database PostgreSQL yang telah disetujui dipakai untuk pilot; jangan membuat
   database/proyek produksi duplikat tanpa audit dan persetujuan.

## Urutan implementasi

- Sprint 0: audit source, Git, konfigurasi, database/volume, backup dan restore.
- Sprint 1: autentikasi, organisasi, anggota, RBAC, tenant isolation.
- Sprint 2: katalog, pemasok, pengadaan, gudang, persediaan.
- Sprint 3: keranjang, pesanan, pembayaran, POS.
- Sprint 4: akuntansi, rekonsiliasi, logistik, laporan, audit.
- Sprint 5: PWA, offline terbatas, Android installability, pilot satu koperasi.
- Sprint 6: hardening, restore drill, monitoring, evaluasi pilot, ekspansi wilayah.

**Status:** struktur dan dokumentasi disiapkan; folder domain yang baru dibuat masih
berupa kerangka. Implementasi, migrasi, integrasi, pengujian E2E, dan deployment harus
dikerjakan serta dibuktikan bertahap.
