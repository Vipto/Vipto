import { NextResponse } from "next/server";
import { signAdminToken } from "@/lib/auth";

export async function POST(request: Request) {
  try {
    const { username, password } = await request.json();

    const expectedUsername = process.env.ADMIN_USERNAME || "admin";
    const expectedPassword = process.env.ADMIN_PASSWORD || "admin@vipto2026";

    if (!username || !password) {
      return NextResponse.json(
        { error: "Username and password are required." },
        { status: 400 }
      );
    }

    if (username !== expectedUsername || password !== expectedPassword) {
      return NextResponse.json(
        { error: "Invalid admin username or password." },
        { status: 401 }
      );
    }

    // Generate JWT token
    const token = await signAdminToken(username);

    const response = NextResponse.json({
      success: true,
      message: "Admin authenticated successfully.",
      user: { username, role: "admin" },
    });

    // Set secure HTTP-only cookie (valid for 24 hours)
    response.cookies.set({
      name: "vipto_admin_token",
      value: token,
      httpOnly: true,
      secure: process.env.NODE_ENV === "production",
      sameSite: "lax",
      maxAge: 60 * 60 * 24, // 1 day
      path: "/",
    });

    return response;
  } catch (error: any) {
    return NextResponse.json(
      { error: "Internal authentication error: " + error.message },
      { status: 500 }
    );
  }
}
