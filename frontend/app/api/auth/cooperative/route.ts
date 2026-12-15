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
  const token = request.cookies.get("kc3000_session")?.value;
  if (!token) return NextResponse.json({ error: "Sesi login tidak ditemukan." }, { status: 401 });

  const payload = await request.json().catch(() => null);
  const cooperativeId = payload?.cooperative_id;
  if (cooperativeId === undefined || cooperativeId === null || !/^\d+$/.test(String(cooperativeId))) {
    return NextResponse.json({ error: "Pilih koperasi yang valid." }, { status: 400 });
  }

  try {
    const upstream = await fetch(`${API_BASE}/dashboard`, {
      headers: {
        Authorization: `Bearer ${token}`,
        "X-Cooperative-Id": String(cooperativeId)
      },
      cache: "no-store"
    });
    if (!upstream.ok) {
      return NextResponse.json({ error: "Akun tidak memiliki akses ke koperasi tersebut." }, { status: upstream.status });
    }

    const response = NextResponse.json({ cooperative: (await upstream.json()).cooperative });
    response.cookies.set("kc3000_cooperative", String(cooperativeId), COOKIE_OPTIONS);
    return response;
  } catch {
    return NextResponse.json({ error: "Tidak dapat memverifikasi koperasi ke backend." }, { status: 502 });
  }
}
