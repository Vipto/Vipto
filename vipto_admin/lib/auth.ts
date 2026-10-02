import { SignJWT, jwtVerify } from "jose";

const JWT_SECRET = new TextEncoder().encode(
  process.env.JWT_SECRET || "vipto_secure_admin_jwt_secret_key_2026_x89f2a4b8c9d1"
);

export interface AdminSession {
  username: string;
  role: "admin";
  issuedAt: number;
}

export async function signAdminToken(username: string): Promise<string> {
  return new SignJWT({ username, role: "admin" })
    .setProtectedHeader({ alg: "HS256" })
    .setIssuedAt()
    .setExpirationTime("24h")
    .sign(JWT_SECRET);
}

export async function verifyAdminToken(token: string): Promise<AdminSession | null> {
  try {
    const { payload } = await jwtVerify(token, JWT_SECRET);
    return {
      username: payload.username as string,
      role: payload.role as "admin",
      issuedAt: payload.iat as number,
    };
  } catch (error) {
    return null;
  }
}
