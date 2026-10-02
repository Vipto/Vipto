"use client";

import { useState } from "react";
import { CheckCircle2, XCircle, Loader2 } from "lucide-react";
import { cn } from "@/lib/utils";
import { toast } from "@/components/toast";

interface SellerVerifyToggleProps {
  sellerId: string;
  initialVerified: boolean;
  onStatusChange?: (newStatus: boolean) => void;
}

export function SellerVerifyToggle({
  sellerId,
  initialVerified,
  onStatusChange,
}: SellerVerifyToggleProps) {
  const [isVerified, setIsVerified] = useState(initialVerified);
  const [loading, setLoading] = useState(false);

  async function handleToggle(e: React.MouseEvent) {
    e.stopPropagation();
    e.preventDefault();

    const targetStatus = !isVerified;
    setLoading(true);

    try {
      const res = await fetch("/api/sellers/verify", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ sellerId, isVerified: targetStatus }),
      });

      if (!res.ok) {
        throw new Error("Failed to update status");
      }

      setIsVerified(targetStatus);
      if (onStatusChange) onStatusChange(targetStatus);

      if (targetStatus) {
        toast.success(
          "Merchant Approved",
          `Store ${sellerId} is now verified with a live badge.`
        );
      } else {
        toast.info(
          "Verification Revoked",
          `Store ${sellerId} is now marked as unverified.`
        );
      }
    } catch (error) {
      console.error("Verification toggle failed:", error);
      toast.error(
        "Verification Failed",
        "Could not update status. Please check network."
      );
    } finally {
      setLoading(false);
    }
  }

  return (
    <button
      onClick={handleToggle}
      disabled={loading}
      className={cn(
        "inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-bold border transition-all duration-200 cursor-pointer disabled:opacity-50 disabled:cursor-not-allowed",
        isVerified
          ? "bg-mint-500/10 text-mint-500 border-mint-500/30 hover:bg-mint-500/20"
          : "bg-slate-800/60 text-slate-400 border-slate-700/60 hover:bg-slate-700/50 hover:text-slate-300"
      )}
      title={isVerified ? "Click to Revoke Verification" : "Click to Approve & Verify Seller"}
    >
      {loading ? (
        <Loader2 className="w-3.5 h-3.5 animate-spin text-blue-400" />
      ) : isVerified ? (
        <CheckCircle2 className="w-3.5 h-3.5 text-mint-500" />
      ) : (
        <XCircle className="w-3.5 h-3.5 text-slate-500" />
      )}
      <span>{isVerified ? "Verified" : "Unverified"}</span>
    </button>
  );
}
