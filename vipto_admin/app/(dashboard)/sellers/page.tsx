"use client";

import { useEffect, useState } from "react";
import { Header } from "@/components/header";
import { SellerVerifyToggle } from "@/components/seller-verify-toggle";
import { fetchSellers } from "@/lib/firebase";
import { SellerWithStats } from "@/lib/types";
import { exportToCSV } from "@/lib/export";
import { useToast } from "@/components/toast";
import {
  Store,
  Search,
  CheckCircle2,
  XCircle,
  MapPin,
  ChevronRight,
  Download,
  RotateCcw,
  AlertCircle,
} from "lucide-react";
import Link from "next/link";

export default function SellersDirectoryPage() {
  const { toast } = useToast();
  const [sellers, setSellers] = useState<SellerWithStats[]>([]);
  const [loading, setLoading] = useState(true);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState<"all" | "verified" | "unverified">("all");
  const [categoryFilter, setCategoryFilter] = useState<string>("all");

  async function loadSellers() {
    try {
      setIsRefreshing(true);
      setErrorMsg(null);
      const data = await fetchSellers();
      setSellers(data);
    } catch (error: any) {
      console.error("Error loading sellers:", error);
      setErrorMsg(error?.message || "Failed to load sellers from database. Check your internet connection.");
      toast.error("Failed to load sellers list.");
    } finally {
      setLoading(false);
      setIsRefreshing(false);
    }
  }

  useEffect(() => {
    loadSellers();
  }, []);

  function handleExportCSV() {
    if (sellers.length === 0) {
      toast.info("No seller data to export.");
      return;
    }

    const exportData = sellers.map((s) => ({
      "Shop ID": s.id,
      "Shop Name": s.name,
      "Category": s.category,
      "Phone": s.phone,
      "Address": s.address,
      "Latitude": s.location?.lat || "0",
      "Longitude": s.location?.lng || "0",
      "Status": s.isVerified ? "Verified" : "Unverified",
      "Product Count": s.productCount,
      "Total Inquiries": s.totalRequests,
      "Confirmed Orders": s.confirmedRequests,
      "Pending Requests": s.pendingRequests,
      "Member Since": s.memberSince || "2026",
    }));

    exportToCSV(exportData, "vipto_sellers_directory");
    toast.success(`Exported ${exportData.length} sellers to CSV.`);
  }

  // Filter options
  const categories = Array.from(
    new Set(sellers.map((s) => s.category || "General Store").filter(Boolean))
  );

  const filteredSellers = sellers.filter((seller) => {
    const matchesSearch =
      seller.name.toLowerCase().includes(search.toLowerCase()) ||
      seller.phone.toLowerCase().includes(search.toLowerCase()) ||
      (seller.address || "").toLowerCase().includes(search.toLowerCase()) ||
      (seller.category || "").toLowerCase().includes(search.toLowerCase());

    const matchesStatus =
      statusFilter === "all"
        ? true
        : statusFilter === "verified"
        ? seller.isVerified
        : !seller.isVerified;

    const matchesCat =
      categoryFilter === "all" || seller.category === categoryFilter;

    return matchesSearch && matchesStatus && matchesCat;
  });

  const verifiedCount = sellers.filter((s) => s.isVerified).length;
  const unverifiedCount = sellers.filter((s) => !s.isVerified).length;

  return (
    <div className="flex-1 flex flex-col min-w-0 font-sans">
      <Header onRefresh={loadSellers} isRefreshing={isRefreshing} />

      <main className="flex-1 p-6 space-y-6 max-w-7xl mx-auto w-full">
        {/* Error Alert Banner */}
        {errorMsg && (
          <div className="p-4 rounded-2xl bg-rose-500/10 border border-rose-500/30 flex flex-col sm:flex-row sm:items-center justify-between gap-3 text-xs text-rose-300">
            <div className="flex items-center gap-2.5">
              <AlertCircle className="w-5 h-5 text-rose-400 shrink-0" />
              <span>{errorMsg}</span>
            </div>
            <button
              onClick={loadSellers}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-rose-600 hover:bg-rose-500 text-white font-bold transition-colors cursor-pointer self-start sm:self-auto"
            >
              <RotateCcw className="w-3.5 h-3.5" />
              <span>Retry Connection</span>
            </button>
          </div>
        )}

        {/* Top Summary Bar */}
        <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
          <div className="glass-panel p-4 rounded-2xl flex items-center justify-between bg-[#0F172A]/70 border border-slate-800">
            <div>
              <span className="text-xs font-semibold text-slate-400 uppercase">Total Sellers</span>
              <h3 className="text-2xl font-black font-mono text-white mt-1">{sellers.length}</h3>
            </div>
            <div className="w-10 h-10 rounded-xl bg-blue-500/10 border border-blue-500/20 flex items-center justify-center text-blue-400">
              <Store className="w-5 h-5" />
            </div>
          </div>

          <div className="glass-panel p-4 rounded-2xl flex items-center justify-between bg-[#0F172A]/70 border border-slate-800">
            <div>
              <span className="text-xs font-semibold text-slate-400 uppercase">Verified Stores</span>
              <h3 className="text-2xl font-black font-mono text-[#10B981] mt-1">{verifiedCount}</h3>
            </div>
            <div className="w-10 h-10 rounded-xl bg-emerald-500/10 border border-emerald-500/20 flex items-center justify-center text-[#10B981]">
              <CheckCircle2 className="w-5 h-5" />
            </div>
          </div>

          <div className="glass-panel p-4 rounded-2xl flex items-center justify-between bg-[#0F172A]/70 border border-slate-800">
            <div>
              <span className="text-xs font-semibold text-slate-400 uppercase">Awaiting Approval</span>
              <h3 className="text-2xl font-black font-mono text-amber-400 mt-1">{unverifiedCount}</h3>
            </div>
            <div className="w-10 h-10 rounded-xl bg-amber-500/10 border border-amber-500/20 flex items-center justify-center text-amber-400">
              <XCircle className="w-5 h-5" />
            </div>
          </div>
        </div>

        {/* Filters & Search Control Bar */}
        <div className="glass-panel p-4 rounded-2xl flex flex-col sm:flex-row gap-3 items-center justify-between bg-[#0F172A]/70 border border-slate-800">
          {/* Search Field */}
          <div className="relative w-full sm:w-80">
            <Search className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
            <input
              type="text"
              placeholder="Search by store, phone, category..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="w-full pl-10 pr-4 py-2 rounded-xl bg-slate-900/80 border border-slate-700/80 text-xs text-white placeholder-slate-500 focus:outline-none focus:border-blue-500"
            />
          </div>

          {/* Filter Pills & CSV Export */}
          <div className="flex flex-wrap items-center gap-2.5 w-full sm:w-auto justify-start sm:justify-end">
            <div className="flex items-center rounded-xl bg-slate-900/80 border border-slate-800 p-1 text-xs">
              <button
                onClick={() => setStatusFilter("all")}
                className={`px-3 py-1 rounded-lg font-medium transition-all cursor-pointer ${
                  statusFilter === "all"
                    ? "bg-blue-600 text-white shadow-sm"
                    : "text-slate-400 hover:text-slate-200"
                }`}
              >
                All ({sellers.length})
              </button>
              <button
                onClick={() => setStatusFilter("verified")}
                className={`px-3 py-1 rounded-lg font-medium transition-all cursor-pointer ${
                  statusFilter === "verified"
                    ? "bg-emerald-600 text-white shadow-sm"
                    : "text-slate-400 hover:text-slate-200"
                }`}
              >
                Verified ({verifiedCount})
              </button>
              <button
                onClick={() => setStatusFilter("unverified")}
                className={`px-3 py-1 rounded-lg font-medium transition-all cursor-pointer ${
                  statusFilter === "unverified"
                    ? "bg-amber-600 text-white shadow-sm"
                    : "text-slate-400 hover:text-slate-200"
                }`}
              >
                Pending ({unverifiedCount})
              </button>
            </div>

            {/* Category selector */}
            {categories.length > 0 && (
              <select
                value={categoryFilter}
                onChange={(e) => setCategoryFilter(e.target.value)}
                className="px-3 py-2 rounded-xl bg-slate-900/80 border border-slate-800 text-xs text-slate-300 focus:outline-none focus:border-blue-500 cursor-pointer"
              >
                <option value="all">All Categories</option>
                {categories.map((cat) => (
                  <option key={cat} value={cat}>
                    {cat}
                  </option>
                ))}
              </select>
            )}

            {/* Export CSV Button */}
            <button
              onClick={handleExportCSV}
              className="px-3 py-2 rounded-xl bg-slate-900/90 hover:bg-slate-800 border border-slate-700/80 text-xs text-slate-200 font-semibold flex items-center gap-1.5 transition-colors cursor-pointer"
            >
              <Download className="w-3.5 h-3.5 text-blue-400" />
              <span>Export CSV</span>
            </button>
          </div>
        </div>

        {/* Sellers Data Table */}
        <div className="glass-panel rounded-2xl overflow-hidden border border-slate-800/80 shadow-xl bg-[#0F172A]/70">
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead className="bg-slate-900/80 border-b border-slate-800 text-slate-400 uppercase tracking-wider font-semibold">
                <tr>
                  <th className="py-3.5 px-4">Store & Owner</th>
                  <th className="py-3.5 px-4">Category</th>
                  <th className="py-3.5 px-4">Phone / ID</th>
                  <th className="py-3.5 px-4">Address / Coordinates</th>
                  <th className="py-3.5 px-4 text-center">Products</th>
                  <th className="py-3.5 px-4 text-center">Inquiries</th>
                  <th className="py-3.5 px-4 text-center">Verification</th>
                  <th className="py-3.5 px-4 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60 text-slate-300">
                {loading ? (
                  <tr>
                    <td colSpan={8} className="py-12 text-center text-slate-500">
                      Loading sellers from Firestore...
                    </td>
                  </tr>
                ) : filteredSellers.length === 0 ? (
                  <tr>
                    <td colSpan={8} className="py-12 text-center text-slate-500">
                      No sellers found matching criteria.
                    </td>
                  </tr>
                ) : (
                  filteredSellers.map((seller) => {
                    const lat = String(seller.location?.lat ?? "0");
                    const lng = String(seller.location?.lng ?? "0");
                    const hasCoords = lat !== "0" && lng !== "0" && lat !== "" && lng !== "" && lat !== "undefined" && lng !== "undefined";
                    const storeInitial = (seller.name || "ST").slice(0, 2).toUpperCase();

                    return (
                      <tr
                        key={seller.id}
                        className="hover:bg-slate-900/50 transition-colors"
                      >
                        {/* Store name */}
                        <td className="py-4 px-4">
                          <div className="flex items-center gap-3">
                            <div className="w-9 h-9 rounded-xl bg-gradient-to-tr from-blue-700 to-indigo-700 border border-blue-500/30 flex items-center justify-center font-bold text-white shrink-0">
                              {storeInitial}
                            </div>
                            <div>
                              <Link
                                href={`/sellers/${seller.phone}`}
                                className="font-bold text-white hover:text-blue-400 block"
                              >
                                {seller.name}
                              </Link>
                              <span className="text-[11px] text-slate-400">
                                Member since: {seller.memberSince || "2026"}
                              </span>
                            </div>
                          </div>
                        </td>

                        {/* Category */}
                        <td className="py-4 px-4">
                          <span className="px-2 py-0.5 rounded-md bg-slate-800 text-slate-300 border border-slate-700/60 font-medium">
                            {seller.category || "General Store"}
                          </span>
                        </td>

                        {/* Phone */}
                        <td className="py-4 px-4 font-mono text-slate-200">
                          {seller.phone}
                        </td>

                        {/* Address */}
                        <td className="py-4 px-4 max-w-xs">
                          <div className="truncate text-slate-300" title={seller.address}>
                            {seller.address || "No address provided"}
                          </div>
                          {hasCoords && (
                            <a
                              href={`https://www.google.com/maps/search/?api=1&query=${lat},${lng}`}
                              target="_blank"
                              rel="noopener noreferrer"
                              className="text-[11px] text-blue-400 hover:underline flex items-center gap-1 mt-0.5 font-mono"
                            >
                              <MapPin className="w-3 h-3 text-rose-400 shrink-0" />
                              <span>{lat.slice(0, 7)}, {lng.slice(0, 7)}</span>
                            </a>
                          )}
                        </td>


                        {/* Products count */}
                        <td className="py-4 px-4 text-center">
                          <span className="px-2.5 py-1 rounded-lg bg-emerald-500/10 text-emerald-400 font-bold font-mono border border-emerald-500/20">
                            {seller.productCount}
                          </span>
                        </td>

                        {/* Requests stats */}
                        <td className="py-4 px-4 text-center">
                          <div className="text-[11px]">
                            <span className="font-bold font-mono text-white">{seller.totalRequests}</span>
                            <span className="text-emerald-400 block font-medium font-mono">
                              ({seller.confirmedRequests} done)
                            </span>
                          </div>
                        </td>

                        {/* Verification toggle */}
                        <td className="py-4 px-4 text-center">
                          <SellerVerifyToggle
                            sellerId={seller.id}
                            initialVerified={Boolean(seller.isVerified)}
                            onStatusChange={(newStatus) => {
                              setSellers((prev) =>
                                prev.map((s) =>
                                  s.id === seller.id ? { ...s, isVerified: newStatus } : s
                                )
                              );
                            }}
                          />
                        </td>

                        {/* Actions */}
                        <td className="py-4 px-4 text-right">
                          <Link
                            href={`/sellers/${seller.phone}`}
                            className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg bg-blue-600/10 hover:bg-blue-600/20 text-blue-400 font-semibold border border-blue-500/30 transition-colors"
                          >
                            <span>Inspect</span>
                            <ChevronRight className="w-3.5 h-3.5" />
                          </Link>
                        </td>
                      </tr>
                    );
                  })
                )}
              </tbody>
            </table>
          </div>
        </div>
      </main>
    </div>
  );
}

