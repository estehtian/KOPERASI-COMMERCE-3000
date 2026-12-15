import { NextRequest, NextResponse } from "next/server";

const API_BASE = process.env.API_BASE_URL || process.env.NEXT_PUBLIC_API_BASE_URL || "http://localhost:3001/api/v1";
const COOKIE_OPTIONS = {
  httpOnly: true,
  secure: process.env.NODE_ENV === "production",
  sameSite: "lax" as const,
  path: "/",
  maxAge: 60 * 60 * 12
};

export async function POST(request: NextRequest) {
  const payload = await request.json().catch(() => null);
  if (!payload || typeof payload.email !== "string" || typeof payload.password !== "string") {
    return NextResponse.json({ error: "Email dan kata sandi wajib diisi." }, { status: 400 });
  }

  try {
    const upstream = await fetch(`${API_BASE}/auth/session`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email: payload.email, password: payload.password }),
      cache: "no-store"
    });

    if (!upstream.ok) {
      return NextResponse.json(
        { error: upstream.status === 401 ? "Email atau kata sandi tidak valid." : "Login belum dapat diproses." },
        { status: upstream.status }
      );
    }

    const data = await upstream.json();
    if (typeof data.token !== "string" || !Array.isArray(data.cooperatives)) {
      return NextResponse.json({ error: "Respons autentikasi backend tidak valid." }, { status: 502 });
    }

    if (data.cooperatives.length === 0) {
      await fetch(`${API_BASE}/auth/session`, {
        method: "DELETE",
        headers: { Authorization: `Bearer ${data.token}` },
        cache: "no-store"
      });
      return NextResponse.json({ error: "Akun belum memiliki keanggotaan koperasi aktif." }, { status: 403 });
    }

    const response = NextResponse.json({ user: data.user, cooperatives: data.cooperatives });
    response.cookies.set("kc3000_session", data.token, COOKIE_OPTIONS);
    response.cookies.set("kc3000_cooperative", "", { ...COOKIE_OPTIONS, maxAge: 0 });
    return response;
  } catch {
    return NextResponse.json({ error: "Backend autentikasi tidak dapat dihubungi." }, { status: 502 });
  }
}
