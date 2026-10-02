"use client";

import { useEffect, useState } from "react";
import { Header } from "@/components/header";
import { fetchAllRequests } from "@/lib/firebase";
import { RequestItem } from "@/lib/types";
import { exportToCSV } from "@/lib/export";
import { useToast } from "@/components/toast";
import {
  Radio,
  Search,
  CheckCircle2,
  Clock,
  XCircle,
  ShoppingBag,
  Store,
  Layers,
  Download,
  RotateCcw,
  AlertCircle,
} from "lucide-react";
import { formatDate, timeAgo } from "@/lib/utils";
import Link from "next/link";

export default function RequestsLiveTrackerPage() {
  const { toast } = useToast();
  const [requests, setRequests] = useState<RequestItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState<"all" | "pending" | "confirmed" | "rejected">("all");

  async function loadRequests() {
    try {
      setIsRefreshing(true);
      setErrorMsg(null);
      const data = await fetchAllRequests();
      setRequests(data);
    } catch (error: any) {
      console.error("Error loading requests:", error);
      setErrorMsg(error?.message || "Failed to load customer requests. Check network connection.");
      toast.error("Failed to load live inquiries.");
    } finally {
      setLoading(false);
      setIsRefreshing(false);
    }
  }

  useEffect(() => {
    loadRequests();
  }, []);

  function handleExportCSV() {
    if (requests.length === 0) {
      toast.info("No inquiries to export.");
      return;
    }

    const exportData = requests.map((r) => ({
      "Request ID": r.id,
      "Product Name": r.productName,
      "Shop Name / ID": r.shopName || r.shopId,
      "Buyer Phone": r.buyerPhone,
      "Status": r.status,
      "Requested Time": r.createdAt,
      "Responded Time": r.respondedAt || "N/A",
    }));

    exportToCSV(exportData, "vipto_buyer_inquiries");
    toast.success(`Exported ${exportData.length} inquiries to CSV.`);
  }

  const filteredRequests = requests.filter((r) => {
    const q = search.toLowerCase();
    const matchesSearch =
      r.productName.toLowerCase().includes(q) ||
      r.buyerPhone.toLowerCase().includes(q) ||
      r.shopId.toLowerCase().includes(q) ||
      (r.shopName || "").toLowerCase().includes(q);

    const matchesStatus =
      statusFilter === "all" ? true : r.status === statusFilter;

    return matchesSearch && matchesStatus;
  });

  const pendingCount = requests.filter((r) => r.status === "pending").length;
  const confirmedCount = requests.filter((r) => r.status === "confirmed").length;
  const rejectedCount = requests.filter((r) => r.status === "rejected").length;
  const conversionRate =
    requests.length > 0
      ? Math.round((confirmedCount / requests.length) * 100)
      : 0;

  return (
    <div className="flex-1 flex flex-col min-w-0 font-sans">
      <Header onRefresh={loadRequests} isRefreshing={isRefreshing} />

      <main className="flex-1 p-6 space-y-6 max-w-7xl mx-auto w-full">
        {/* Error Alert Banner */}
        {errorMsg && (
          <div className="p-4 rounded-2xl bg-rose-500/10 border border-rose-500/30 flex flex-col sm:flex-row sm:items-center justify-between gap-3 text-xs text-rose-300">
            <div className="flex items-center gap-2.5">
              <AlertCircle className="w-5 h-5 text-rose-400 shrink-0" />
              <span>{errorMsg}</span>
            </div>
            <button
              onClick={loadRequests}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-rose-600 hover:bg-rose-500 text-white font-bold transition-colors cursor-pointer self-start sm:self-auto"
            >
              <RotateCcw className="w-3.5 h-3.5" />
              <span>Retry Connection</span>
            </button>
          </div>
        )}

        {/* Summary Metrics */}
        <div className="grid grid-cols-1 sm:grid-cols-4 gap-4">
          <div className="glass-panel p-4 rounded-2xl flex items-center justify-between bg-[#0F172A]/70 border border-slate-800">
            <div>
              <span className="text-xs font-semibold text-slate-400 uppercase">Total Inquiries</span>
              <h3 className="text-2xl font-black font-mono text-white mt-1">{requests.length}</h3>
            </div>
            <div className="w-10 h-10 rounded-xl bg-blue-500/10 border border-blue-500/20 flex items-center justify-center text-blue-400">
              <Radio className="w-5 h-5" />
            </div>
          </div>

          <div className="glass-panel p-4 rounded-2xl flex items-center justify-between bg-[#0F172A]/70 border border-slate-800">
            <div>
              <span className="text-xs font-semibold text-slate-400 uppercase">Pending Action</span>
              <h3 className="text-2xl font-black font-mono text-amber-400 mt-1">{pendingCount}</h3>
            </div>
            <div className="w-10 h-10 rounded-xl bg-amber-500/10 border border-amber-500/20 flex items-center justify-center text-amber-400">
              <Clock className="w-5 h-5" />
            </div>
          </div>

          <div className="glass-panel p-4 rounded-2xl flex items-center justify-between bg-[#0F172A]/70 border border-slate-800">
            <div>
              <span className="text-xs font-semibold text-slate-400 uppercase">Confirmed Deals</span>
              <h3 className="text-2xl font-black font-mono text-[#10B981] mt-1">{confirmedCount}</h3>
            </div>
            <div className="w-10 h-10 rounded-xl bg-emerald-500/10 border border-emerald-500/20 flex items-center justify-center text-[#10B981]">
              <CheckCircle2 className="w-5 h-5" />
            </div>
          </div>

          <div className="glass-panel p-4 rounded-2xl flex items-center justify-between bg-[#0F172A]/70 border border-slate-800">
            <div>
              <span className="text-xs font-semibold text-slate-400 uppercase">Conversion Rate</span>
              <h3 className="text-2xl font-black font-mono text-indigo-400 mt-1">{conversionRate}%</h3>
            </div>
            <div className="w-10 h-10 rounded-xl bg-indigo-500/10 border border-indigo-500/20 flex items-center justify-center text-indigo-400">
              <Layers className="w-5 h-5" />
            </div>
          </div>
        </div>

        {/* Filter Controls & CSV Export */}
        <div className="glass-panel p-4 rounded-2xl flex flex-col sm:flex-row gap-3 items-center justify-between bg-[#0F172A]/70 border border-slate-800">
          <div className="relative w-full sm:w-80">
            <Search className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
            <input
              type="text"
              placeholder="Search by buyer phone, shop, item..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="w-full pl-10 pr-4 py-2 rounded-xl bg-slate-900/80 border border-slate-700/80 text-xs text-white placeholder-slate-500 focus:outline-none focus:border-blue-500"
            />
          </div>

          <div className="flex flex-wrap items-center gap-2.5 w-full sm:w-auto justify-start sm:justify-end">
            <div className="flex items-center rounded-xl bg-slate-900/80 border border-slate-800 p-1 text-xs">
              <button
                onClick={() => setStatusFilter("all")}
                className={`px-3 py-1 rounded-lg font-medium transition-all cursor-pointer ${
                  statusFilter === "all" ? "bg-blue-600 text-white shadow-sm" : "text-slate-400 hover:text-white"
                }`}
              >
                All ({requests.length})
              </button>
              <button
                onClick={() => setStatusFilter("pending")}
                className={`px-3 py-1 rounded-lg font-medium transition-all cursor-pointer ${
                  statusFilter === "pending" ? "bg-amber-600 text-white shadow-sm" : "text-slate-400 hover:text-white"
                }`}
              >
                Pending ({pendingCount})
              </button>
              <button
                onClick={() => setStatusFilter("confirmed")}
                className={`px-3 py-1 rounded-lg font-medium transition-all cursor-pointer ${
                  statusFilter === "confirmed" ? "bg-emerald-600 text-white shadow-sm" : "text-slate-400 hover:text-white"
                }`}
              >
                Confirmed ({confirmedCount})
              </button>
              <button
                onClick={() => setStatusFilter("rejected")}
                className={`px-3 py-1 rounded-lg font-medium transition-all cursor-pointer ${
                  statusFilter === "rejected" ? "bg-rose-600 text-white shadow-sm" : "text-slate-400 hover:text-white"
                }`}
              >
                Rejected ({rejectedCount})
              </button>
            </div>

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

        {/* Requests Table */}
        <div className="glass-panel rounded-2xl overflow-hidden border border-slate-800/80 shadow-xl bg-[#0F172A]/70">
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead className="bg-slate-900/80 border-b border-slate-800 text-slate-400 uppercase tracking-wider font-semibold">
                <tr>
                  <th className="py-3.5 px-4">Item Inquired</th>
                  <th className="py-3.5 px-4">Target Merchant Store</th>
                  <th className="py-3.5 px-4">Buyer Phone</th>
                  <th className="py-3.5 px-4 text-center">Status</th>
                  <th className="py-3.5 px-4">Requested Time</th>
                  <th className="py-3.5 px-4">Responded Time</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60 text-slate-300">
                {loading ? (
                  <tr>
                    <td colSpan={6} className="py-12 text-center text-slate-500">
                      Loading inquiries from Firestore...
                    </td>
                  </tr>
                ) : filteredRequests.length === 0 ? (
                  <tr>
                    <td colSpan={6} className="py-12 text-center text-slate-500">
                      No customer requests found matching criteria.
                    </td>
                  </tr>
                ) : (
                  filteredRequests.map((req) => (
                    <tr key={req.id} className="hover:bg-slate-900/50 transition-colors">
                      {/* Product Name & Thumbnail */}
                      <td className="py-3 px-4">
                        <div className="flex items-center gap-3">
                          <div className="w-10 h-10 rounded-lg bg-slate-950 border border-slate-800 overflow-hidden shrink-0 flex items-center justify-center">
                            {req.imageUrl ? (
                              <img
                                src={req.imageUrl}
                                alt={req.productName}
                                className="w-full h-full object-cover"
                              />
                            ) : (
                              <ShoppingBag className="w-4 h-4 text-slate-500" />
                            )}
                          </div>
                          <div>
                            <span className="font-bold text-white block truncate max-w-xs">
                              {req.productName}
                            </span>
                            <span className="text-[11px] text-slate-500 font-mono">
                              Doc: {req.id}
                            </span>
                          </div>
                        </div>
                      </td>

                      {/* Store */}
                      <td className="py-3 px-4">
                        <Link
                          href={`/sellers/${req.shopId}`}
                          className="text-blue-400 hover:underline flex items-center gap-1 font-semibold font-mono"
                        >
                          <Store className="w-3.5 h-3.5" />
                          <span>{req.shopName || req.shopId}</span>
                        </Link>
                        <span className="text-[10px] text-slate-500 font-mono block mt-0.5">
                          {req.shopId}
                        </span>
                      </td>

                      {/* Buyer Phone */}
                      <td className="py-3 px-4 font-mono text-slate-200">
                        {req.buyerPhone || "N/A"}
                      </td>

                      {/* Status */}
                      <td className="py-3 px-4 text-center">
                        <span
                          className={`inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-[10px] font-bold uppercase font-mono ${
                            req.status === "confirmed"
                              ? "bg-emerald-500/10 text-[#10B981] border border-emerald-500/20"
                              : req.status === "rejected"
                              ? "bg-rose-500/10 text-rose-400 border border-rose-500/20"
                              : "bg-amber-500/10 text-amber-400 border border-amber-500/20"
                          }`}
                        >
                          {req.status === "confirmed" && <CheckCircle2 className="w-3 h-3" />}
                          {req.status === "pending" && <Clock className="w-3 h-3" />}
                          {req.status === "rejected" && <XCircle className="w-3 h-3" />}
                          <span>{req.status}</span>
                        </span>
                      </td>

                      {/* Requested At */}
                      <td className="py-3 px-4 text-slate-300 font-mono">
                        <span className="block">{formatDate(req.createdAt)}</span>
                        <span className="text-[10px] text-slate-500">{timeAgo(req.createdAt)}</span>
                      </td>

                      {/* Responded At */}
                      <td className="py-3 px-4 text-slate-400 font-mono">
                        {req.respondedAt ? (
                          <>
                            <span className="block">{formatDate(req.respondedAt)}</span>
                            <span className="text-[10px] text-slate-500">{timeAgo(req.respondedAt)}</span>
                          </>
                        ) : (
                          <span className="text-slate-500 italic text-[11px] font-sans">Awaiting reply</span>
                        )}
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </div>
      </main>
    </div>
  );
}

