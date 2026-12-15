import { NextRequest, NextResponse } from "next/server";

const API_BASE = process.env.API_BASE_URL || process.env.NEXT_PUBLIC_API_BASE_URL || "http://localhost:3001/api/v1";

export async function GET(request: NextRequest) {
  const token = request.cookies.get("kc3000_session")?.value;
  const cooperativeId = request.cookies.get("kc3000_cooperative")?.value;
  if (!token || !cooperativeId) {
    return NextResponse.json({ error: "Login dan pemilihan koperasi diperlukan." }, { status: 401 });
  }

  try {
    const upstream = await fetch(`${API_BASE}/dashboard`, {
      headers: {
        Authorization: `Bearer ${token}`,
        "X-Cooperative-Id": cooperativeId
      },
      cache: "no-store"
    });
    const data = await upstream.json().catch(() => ({ error: "Respons backend tidak valid." }));
    return NextResponse.json(data, { status: upstream.status });
  } catch {
    return NextResponse.json({ error: "Backend tidak dapat dihubungi." }, { status: 502 });
  }
}
