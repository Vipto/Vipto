import { NextResponse } from "next/server";
import { toggleSellerVerification } from "@/lib/firebase";

export async function POST(request: Request) {
  try {
    const { sellerId, isVerified } = await request.json();

    if (!sellerId) {
      return NextResponse.json({ error: "Seller ID is required" }, { status: 400 });
    }

    const success = await toggleSellerVerification(sellerId, isVerified);
    if (!success) {
      return NextResponse.json({ error: "Failed to update seller verification status" }, { status: 500 });
    }

    return NextResponse.json({
      success: true,
      message: `Seller verification status set to ${isVerified}`,
      isVerified,
    });
  } catch (error: any) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }
}
