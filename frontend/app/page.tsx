"use client";

import { useCallback, useEffect, useState, type FormEvent } from "react";

type Cooperative = { id: number; name: string; role: string };
type Dashboard = {
  currency: string;
  cooperative: { id: number; name: string };
  summary: { products: number; low_stock: number; inventory_value: number };
  recent_products: { id: number; name: string; sku: string; price: string; stock: number }[];
};

const rupiah = (value: number | string) => new Intl.NumberFormat("id-ID", {
  style: "currency", currency: "IDR", maximumFractionDigits: 0
}).format(Number(value || 0));

export default function Home() {
  const [data, setData] = useState<Dashboard | null>(null);
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(true);
  const [authRequired, setAuthRequired] = useState(false);
  const [authBusy, setAuthBusy] = useState(false);
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [cooperatives, setCooperatives] = useState<Cooperative[]>([]);
  const [selectedCooperative, setSelectedCooperative] = useState("");

  const loadDashboard = useCallback(async () => {
    setLoading(true);
    try {
      const response = await fetch("/api/dashboard", { cache: "no-store" });
      if (response.status === 401 || response.status === 403) {
        setData(null);
        setAuthRequired(true);
        return;
      }
      const result = await response.json();
      if (!response.ok) throw new Error(result.error || "Dashboard belum dapat dimuat.");
      setData(result);
      setAuthRequired(false);
      setError("");
    } catch (e) {
      setError(e instanceof Error ? e.message : "Terjadi kesalahan.");
    } finally {
      setLoading(false);
    }
  }, []);

  useEffect(() => { void loadDashboard(); }, [loadDashboard]);

  const chooseCooperative = async (cooperativeId: string) => {
    setAuthBusy(true);
    setError("");
    try {
      const response = await fetch("/api/auth/cooperative", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ cooperative_id: cooperativeId })
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.error || "Koperasi tidak dapat dipilih.");
      setAuthRequired(false);
      setCooperatives([]);
      await loadDashboard();
    } catch (e) {
      setError(e instanceof Error ? e.message : "Gagal memilih koperasi.");
    } finally {
      setAuthBusy(false);
    }
  };

  const handleLogin = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setAuthBusy(true);
    setError("");
    try {
      const response = await fetch("/api/auth/session", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email, password })
      });
      const result = await response.json();
      if (!response.ok) throw new Error(result.error || "Login gagal.");
      const available: Cooperative[] = result.cooperatives || [];
      if (available.length === 0) throw new Error("Akun belum memiliki keanggotaan koperasi aktif. Hubungi administrator.");
      setCooperatives(available);
      setSelectedCooperative(String(available[0].id));
      setPassword("");
      if (available.length === 1) {
        await chooseCooperative(String(available[0].id));
      }
    } catch (e) {
      setError(e instanceof Error ? e.message : "Login gagal.");
    } finally {
      setAuthBusy(false);
    }
  };

  const handleLogout = async () => {
    setAuthBusy(true);
    try { await fetch("/api/auth/logout", { method: "POST" }); } catch { /* clear local view regardless */ }
    setData(null);
    setCooperatives([]);
    setPassword("");
    setAuthRequired(true);
    setAuthBusy(false);
  };

  return (
    <main className="shell">
      <aside className="sidebar">
        <div className="brand"><span className="brand-mark">KC</span><div><b>KOPERASI COMMERCE</b><small>COOPERATIVE PLATFORM</small></div></div>
        <nav aria-label="Navigasi utama">
          <a className="active" href="#dashboard">◫ <span>Dashboard</span></a>
          <a href="#products">▦ <span>Produk & Stok</span></a>
          <a href="#sales">▤ <span>Penjualan</span></a>
          <a href="#customers">♙ <span>Anggota</span></a>
          <a href="#finance">◎ <span>Keuangan</span></a>
          <a href="#reports">▥ <span>Laporan</span></a>
          <a href="#settings">⚙ <span>Pengaturan</span></a>
        </nav>
        <div className="sidebar-note"><b>Platform multi-koperasi</b><p>Setiap ruang kerja dibatasi oleh keanggotaan dan hak akses koperasi yang diverifikasi server.</p></div>
      </aside>
      <section className="content" id="dashboard">
        <header className="topbar">
          <div><span className="eyebrow">PUSAT KENDALI KOPERASI</span><h1>Dashboard</h1><p>Ringkasan operasional koperasi aktif.</p></div>
          {data && <div className="user"><span className="avatar">K</span><span><b>{data.cooperative.name}</b><small>Ruang kerja terverifikasi</small></span><button className="logout-button" onClick={handleLogout} disabled={authBusy}>Keluar</button></div>}
        </header>

        {authRequired ? (
          <section className="auth-card">
            <span className="eyebrow">AKSES AMAN</span>
            {cooperatives.length > 1 ? (
              <>
                <h2>Pilih koperasi</h2>
                <p>Akun Anda terdaftar pada beberapa koperasi. Pilih ruang kerja yang akan dibuka.</p>
                <form onSubmit={(event) => { event.preventDefault(); void chooseCooperative(selectedCooperative); }}>
                  <label htmlFor="cooperative">Koperasi</label>
                  <select id="cooperative" value={selectedCooperative} onChange={(event) => setSelectedCooperative(event.target.value)}>
                    {cooperatives.map((cooperative) => <option key={cooperative.id} value={cooperative.id}>{cooperative.name} — {cooperative.role}</option>)}
                  </select>
                  <button type="submit" disabled={authBusy || !selectedCooperative}>{authBusy ? "Memverifikasi..." : "Masuk ke koperasi"}</button>
                </form>
              </>
            ) : (
              <>
                <h2>Masuk ke KOPERASI COMMERCE 3000</h2>
                <p>Gunakan akun yang dibuat oleh administrator koperasi.</p>
                <form onSubmit={handleLogin}>
                  <label htmlFor="email">Email</label>
                  <input id="email" type="email" autoComplete="username" value={email} onChange={(event) => setEmail(event.target.value)} required />
                  <label htmlFor="password">Kata sandi</label>
                  <input id="password" type="password" autoComplete="current-password" value={password} onChange={(event) => setPassword(event.target.value)} required />
                  <button type="submit" disabled={authBusy}>{authBusy ? "Memproses..." : "Masuk"}</button>
                </form>
              </>
            )}
            {error && <div className="notice" role="alert">{error}</div>}
            <small className="auth-footnote">Sesi dilindungi cookie HttpOnly. Token autentikasi tidak disimpan di localStorage.</small>
          </section>
        ) : (
          <>
            <section className="welcome"><div><span className="eyebrow light">KOPERASI COMMERCE 3000</span><h2>Operasional lebih teratur,<br/>layanan anggota lebih mudah.</h2><p>Kelola produk dan pantau persediaan dalam ruang kerja koperasi yang terisolasi.</p></div><div className="orb" aria-hidden="true">KC</div></section>
            {error && <div className="notice" role="alert">{error}</div>}
            {loading ? <p className="muted">Memuat data...</p> : <section className="stats">
              <article className="stat"><span>Total produk</span><b>{data?.summary.products ?? "—"}</b><small>Produk koperasi aktif</small></article>
              <article className="stat"><span>Stok menipis</span><b>{data?.summary.low_stock ?? "—"}</b><small>Stok 5 unit atau kurang</small></article>
              <article className="stat"><span>Nilai persediaan</span><b>{rupiah(data?.summary.inventory_value ?? 0)}</b><small>Harga × jumlah stok</small></article>
            </section>}
            <section className="panel" id="products"><div className="panel-head"><div><h3>Produk terbaru</h3><p>Data dibatasi pada koperasi aktif</p></div><span className="pill">Tenant-scoped</span></div>
              {data?.recent_products?.length ? <div className="table-wrap"><table><thead><tr><th>Nama produk</th><th>SKU</th><th>Harga</th><th>Stok</th></tr></thead><tbody>{data.recent_products.map(p => <tr key={p.id}><td>{p.name}</td><td>{p.sku}</td><td>{rupiah(p.price)}</td><td><span className={p.stock <= 5 ? "low" : "stock"}>{p.stock} unit</span></td></tr>)}</tbody></table></div> : <div className="empty">Belum ada produk pada koperasi ini. Produk lama tanpa pemilik koperasi tidak ditampilkan sampai dipetakan secara resmi.</div>}
            </section>
            <section className="quick"><div><h3>Fondasi keamanan aktif</h3><p>Dashboard mengambil data melalui server Next.js. Token sesi berada pada cookie HttpOnly dan setiap permintaan backend diverifikasi berdasarkan keanggotaan koperasi.</p></div><a href="https://www.ruby-lang.org/en/documentation/" target="_blank" rel="noreferrer">Dokumentasi Ruby ↗</a></section>
            <footer>KOPERASI COMMERCE 3000 · Platform Web + PWA · Mata uang tampilan: Rupiah (IDR)</footer>
          </>
        )}
      </section>
    </main>
  );
}
