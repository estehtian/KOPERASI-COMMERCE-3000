import { NextRequest, NextResponse } from "next/server";

const API_BASE = process.env.API_BASE_URL || process.env.NEXT_PUBLIC_API_BASE_URL || "http://localhost:3001/api/v1";

export async function POST(request: NextRequest) {
  const token = request.cookies.get("kc3000_session")?.value;
  if (token) {
    try {
      await fetch(`${API_BASE}/auth/session`, {
        method: "DELETE",
        headers: { Authorization: `Bearer ${token}` },
        cache: "no-store"
      });
    } catch {
      // Local cookies are still cleared even if the backend is temporarily unavailable.
    }
  }

  const response = NextResponse.json({ success: true });
  response.cookies.set("kc3000_session", "", { httpOnly: true, secure: process.env.NODE_ENV === "production", sameSite: "lax", path: "/", maxAge: 0 });
  response.cookies.set("kc3000_cooperative", "", { httpOnly: true, secure: process.env.NODE_ENV === "production", sameSite: "lax", path: "/", maxAge: 0 });
  return response;
}
