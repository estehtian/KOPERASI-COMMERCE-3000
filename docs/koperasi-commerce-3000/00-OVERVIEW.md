# KOPERASI COMMERCE 3000 — Implementation Master

## Mandat proyek (tidak boleh berubah)
- Produk: platform commerce dan manajemen operasional koperasi desa/kelurahan.
- Skala: jaringan banyak koperasi dalam satu kabupaten.
- Strategi: satu koperasi pilot, lalu ekspansi bertahap.
- Kanal: web responsif + Android melalui PWA terlebih dahulu.
- Fondasi: pertahankan monorepo FUTURE CORE 3000 (Next.js 14/TypeScript + Rails 7.2 API + PostgreSQL + Docker Compose).
- Prinsip: hemat biaya, satu aplikasi, satu database produksi terkelola, isolasi tenant kuat.
- Tidak membuat proyek/database duplikat dan tidak mengubah `main` tanpa persetujuan.

## Batas paket ini
Paket ini adalah implementation kit dan spesifikasi implementasi yang ditambahkan di samping starter asli. Kode asli starter tidak ditimpa. Ini bukan aplikasi siap produksi: fitur keamanan dan transaksi wajib diimplementasikan serta diuji sebelum data nyata digunakan.

## Tahap implementasi
1. Audit baseline dan backup.
2. Identitas koperasi, autentikasi, RBAC, tenant isolation.
3. Katalog, supplier, gudang, stok.
4. Keranjang, checkout, pesanan, pembayaran.
5. POS dan transaksi offline-terkendali.
6. Akuntansi, jurnal, rekonsiliasi, laporan.
7. PWA Android, notifikasi.
8. Pilot, security review, backup-restore test.
9. Onboarding koperasi lain dan marketplace antarkoperasi.

## Definition of done
Tidak boleh dinyatakan selesai sebelum semua acceptance criteria di `09-TEST-AND-RELEASE-GATES.md` terpenuhi, hasil CI tersedia, backup dapat dipulihkan, dan uji isolasi tenant lulus.
