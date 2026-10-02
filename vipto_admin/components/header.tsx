"use client";

import { usePathname } from "next/navigation";
import {
  RefreshCw,
} from "lucide-react";

const pageTitles: Record<string, { title: string; subtitle: string }> = {
  "/": { title: "Operations Overview", subtitle: "Real-time metrics for Vipto ecosystem" },
  "/sellers": { title: "Sellers & Stores Directory", subtitle: "Manage merchant accounts, approvals and stores" },
  "/users": { title: "Buyers & Users Directory", subtitle: "Registered customers and activity logs" },
  "/products": { title: "Global Product Catalog", subtitle: "Inspect, verify, and moderate merchant products" },
  "/requests": { title: "Live Inquiries & Order Requests", subtitle: "Track buyer-to-seller interactions in real-time" },
};

interface HeaderProps {
  onRefresh?: () => void;
  isRefreshing?: boolean;
}

export function Header({ onRefresh, isRefreshing }: HeaderProps) {
  const pathname = usePathname();
  const currentMeta = pageTitles[pathname] || {
    title: "Admin Console",
    subtitle: "Vipto Multi-Vendor Management Platform",
  };

  return (
    <header className="h-16 border-b border-slate-800/80 bg-[#0B1440]/90 backdrop-blur-md px-6 flex items-center justify-between sticky top-0 z-30 font-sans">
      <div>
        <h1 className="text-base font-bold text-white tracking-tight flex items-center gap-2">
          {currentMeta.title}
        </h1>
        <p className="text-xs text-slate-300 font-medium hidden sm:block">
          {currentMeta.subtitle}
        </p>
      </div>

      <div className="flex items-center gap-3">
        {/* Firestore Sync Badge */}
        <div className="hidden md:flex items-center gap-2 px-2.5 py-1 rounded-full bg-emerald-500/10 border border-emerald-500/20 text-[#10B981] text-xs font-semibold">
          <span className="w-2 h-2 rounded-full bg-[#10B981] animate-pulse" />
          <span>Firestore Live</span>
        </div>

        {/* Manual Refresh Button */}
        {onRefresh && (
          <button
            onClick={onRefresh}
            disabled={isRefreshing}
            className="flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-slate-900/90 hover:bg-slate-800 border border-slate-700/80 text-xs font-semibold text-slate-200 transition-all disabled:opacity-50 cursor-pointer"
            title="Refresh current data"
          >
            <RefreshCw className={`w-3.5 h-3.5 ${isRefreshing ? "animate-spin text-blue-400" : "text-slate-400"}`} />
            <span className="hidden sm:inline">{isRefreshing ? "Syncing..." : "Sync"}</span>
          </button>
        )}

        <div className="h-4 w-[1px] bg-slate-800" />

        {/* Admin Badge */}
        <div className="flex items-center gap-2 pl-1">
          <div className="w-8 h-8 rounded-xl bg-gradient-to-tr from-blue-600 to-indigo-600 flex items-center justify-center text-xs font-bold text-white ring-2 ring-blue-500/30">
            AD
          </div>
        </div>
      </div>
    </header>
  );
}

