import { type ClassValue, clsx } from "clsx";
import { twMerge } from "tailwind-merge";

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs));
}

export function formatCurrency(amount: string | number): string {
  const num = typeof amount === "string" ? parseFloat(amount) : amount;
  if (isNaN(num)) return "₹0";
  return new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    maximumFractionDigits: 0,
  }).format(num);
}

export function formatDate(dateStr: string): string {
  if (!dateStr) return "N/A";
  try {
    const d = new Date(dateStr);
    if (isNaN(d.getTime())) return dateStr;
    return d.toLocaleDateString("en-IN", {
      day: "numeric",
      month: "short",
      year: "numeric",
      hour: "2-digit",
      minute: "2-digit",
    });
  } catch {
    return dateStr;
  }
}

export function timeAgo(dateStr: string): string {
  if (!dateStr) return "recently";
  try {
    const d = new Date(dateStr);
    const now = new Date();
    const diffSec = Math.floor((now.getTime() - d.getTime()) / 1000);

    if (diffSec < 60) return "just now";
    if (diffSec < 3600) return `${Math.floor(diffSec / 60)}m ago`;
    if (diffSec < 86400) return `${Math.floor(diffSec / 3600)}h ago`;
    if (diffSec < 604800) return `${Math.floor(diffSec / 86400)}d ago`;
    return d.toLocaleDateString("en-IN", { month: "short", day: "numeric" });
  } catch {
    return "recently";
  }
}

export function formatCoords(lat?: string | number, lng?: string | number): string {
  if (lat === undefined || lng === undefined || lat === null || lng === null) return "0, 0";
  const sLat = String(lat).trim();
  const sLng = String(lng).trim();
  if (sLat === "0" && sLng === "0") return "0, 0";
  return `${sLat.substring(0, 7)}, ${sLng.substring(0, 7)}`;
}

export function getCategoryBadge(category: string): { bg: string; text: string; border: string } {
  const cat = (category || "").toLowerCase();
  if (cat.includes("elect")) return { bg: "bg-blue-500/10", text: "text-blue-400", border: "border-blue-500/20" };
  if (cat.includes("cloth") || cat.includes("fash")) return { bg: "bg-purple-500/10", text: "text-purple-400", border: "border-purple-500/20" };
  if (cat.includes("groc") || cat.includes("food")) return { bg: "bg-emerald-500/10", text: "text-emerald-400", border: "border-emerald-500/20" };
  if (cat.includes("foot") || cat.includes("shoe")) return { bg: "bg-amber-500/10", text: "text-amber-400", border: "border-amber-500/20" };
  return { bg: "bg-slate-500/10", text: "text-slate-300", border: "border-slate-500/20" };
}

