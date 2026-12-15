"use client";

import { useEffect, useState } from "react";

type Dashboard = {
  currency: string;
  summary: { products: number; low_stock: number; inventory_value: number };
  recent_products: { id: number; name: string; sku: string; price: string; stock: number }[];
};

const api = process.env.NEXT_PUBLIC_API_BASE_URL || "http://localhost:3001/api/v1";
const rupiah = (value: number | string) => new Intl.NumberFormat("id-ID", {
  style: "currency", currency: "IDR", maximumFractionDigits: 0
}).format(Number(value || 0));

export default function Home() {
  const [data, setData] = useState<Dashboard | null>(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    fetch(`${api}/dashboard`)
      .then((r) => { if (!r.ok) throw new Error("Backend belum merespons."); return r.json(); })
      .then(setData)
      .catch((e: Error) => setError(e.message))
      .finally(() => setLoading(false));
  }, []);

  return (
    <main className="shell">
      <aside className="sidebar">
        <div className="brand"><span className="brand-mark">FC</span><div><b>FUTURE CORE</b><small>BUSINESS CENTER</small></div></div>
        <nav aria-label="Navigasi utama">
          <a className="active" href="#dashboard">◫ <span>Dashboard</span></a>
          <a href="#products">▦ <span>Produk & Stok</span></a>
          <a href="#sales">▤ <span>Penjualan</span></a>
          <a href="#customers">♙ <span>Pelanggan</span></a>
          <a href="#finance">◎ <span>Keuangan</span></a>
          <a href="#reports">▥ <span>Laporan</span></a>
          <a href="#settings">⚙ <span>Pengaturan</span></a>
        </nav>
        <div className="sidebar-note"><b>Mulai dengan mudah</b><p>Kelola usaha Anda dari satu tempat. Modul akan diaktifkan bertahap setelah diuji.</p></div>
      </aside>
      <section className="content" id="dashboard">
        <header className="topbar"><div><span className="eyebrow">PUSAT KENDALI USAHA</span><h1>Dashboard</h1><p>Selamat datang. Berikut ringkasan bisnis Anda.</p></div><div className="user"><span className="avatar">U</span><span><b>Pengguna</b><small>Ruang kerja demo</small></span></div></header>
        <section className="welcome"><div><span className="eyebrow light">FUTURE CORE 3000</span><h2>Bisnis lebih teratur,<br/>keputusan lebih mudah.</h2><p>Kelola produk dan pantau persediaan dari satu tempat.</p></div><div className="orb" aria-hidden="true">FC</div></section>
        {error && <div className="notice">Backend belum tersambung: {error} Pastikan Rails berjalan di port 3001.</div>}
        {loading ? <p className="muted">Memuat data...</p> : <section className="stats">
          <article className="stat"><span>Total produk</span><b>{data?.summary.products ?? "—"}</b><small>Produk terdaftar</small></article>
          <article className="stat"><span>Stok menipis</span><b>{data?.summary.low_stock ?? "—"}</b><small>Stok 5 unit atau kurang</small></article>
          <article className="stat"><span>Nilai persediaan</span><b>{rupiah(data?.summary.inventory_value ?? 0)}</b><small>Harga × jumlah stok</small></article>
        </section>}
        <section className="panel" id="products"><div className="panel-head"><div><h3>Produk terbaru</h3><p>Data dari backend Ruby on Rails</p></div><span className="pill">Data demo</span></div>
          {data?.recent_products?.length ? <div className="table-wrap"><table><thead><tr><th>Nama produk</th><th>SKU</th><th>Harga</th><th>Stok</th></tr></thead><tbody>{data.recent_products.map(p => <tr key={p.id}><td>{p.name}</td><td>{p.sku}</td><td>{rupiah(p.price)}</td><td><span className={p.stock <= 5 ? "low" : "stock"}>{p.stock} unit</span></td></tr>)}</tbody></table></div> : <div className="empty">Belum ada data produk. Jalankan seed demo pada backend.</div>}
        </section>
        <section className="quick"><div><h3>Langkah berikutnya</h3><p>Fondasi sudah disiapkan. Fitur transaksi, pelanggan, dan laporan keuangan perlu dibangun serta diuji sebelum dipakai operasional.</p></div><a href="https://www.ruby-lang.org/en/documentation/" target="_blank" rel="noreferrer">Panduan Ruby ↗</a></section>
        <footer>FUTURE CORE 3000 · Fondasi MVP · Mata uang tampilan: Rupiah (IDR)</footer>
      </section>
    </main>
  );
}
