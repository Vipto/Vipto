"use client";

import { useEffect, useState } from "react";
import { Header } from "@/components/header";
import { UserDetailModal } from "@/components/user-detail-modal";
import { fetchBuyers, fetchAllRequests } from "@/lib/firebase";
import { User, RequestItem } from "@/lib/types";
import { exportToCSV } from "@/lib/export";
import { useToast } from "@/components/toast";
import {
  Users,
  Search,
  MapPin,
  ExternalLink,
  ChevronRight,
  Download,
  RotateCcw,
  AlertCircle,
} from "lucide-react";
import { formatDate } from "@/lib/utils";

export default function BuyersDirectoryPage() {
  const { toast } = useToast();
  const [buyers, setBuyers] = useState<User[]>([]);
  const [requests, setRequests] = useState<RequestItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const [search, setSearch] = useState("");
  const [selectedUser, setSelectedUser] = useState<User | null>(null);

  async function loadData() {
    try {
      setIsRefreshing(true);
      setErrorMsg(null);
      const [buyersData, requestsData] = await Promise.all([
        fetchBuyers(),
        fetchAllRequests(),
      ]);
      setBuyers(buyersData);
      setRequests(requestsData);
    } catch (error: any) {
      console.error("Failed to load buyers:", error);
      setErrorMsg(error?.message || "Failed to load buyers list. Please check your connection.");
      toast.error("Failed to load buyers directory.");
    } finally {
      setLoading(false);
      setIsRefreshing(false);
    }
  }

  useEffect(() => {
    loadData();
  }, []);

  function handleExportCSV() {
    if (buyers.length === 0) {
      toast.info("No buyers data to export.");
      return;
    }

    const exportData = buyers.map((buyer) => {
      const userReqs = getUserRequests(buyer);
      return {
        "Buyer ID": buyer.id,
        "Buyer Name": buyer.name || "Anonymous Buyer",
        "Phone": buyer.phone || buyer.id,
        "Latitude": buyer.location?.lat || "0",
        "Longitude": buyer.location?.lng || "0",
        "Inquiries Placed": userReqs.length,
        "Registered At": buyer.createdAt,
      };
    });

    exportToCSV(exportData, "vipto_registered_buyers");
    toast.success(`Exported ${exportData.length} buyers to CSV.`);
  }

  const filteredBuyers = buyers.filter((buyer) => {
    const q = search.toLowerCase();
    return (
      buyer.name.toLowerCase().includes(q) ||
      buyer.phone.toLowerCase().includes(q) ||
      buyer.id.toLowerCase().includes(q)
    );
  });

  // Calculate requests per user
  function getUserRequests(user: User): RequestItem[] {
    return requests.filter(
      (r) =>
        r.userId === user.id ||
        (user.phone && r.buyerPhone.includes(user.phone.replace("+91", "")))
    );
  }

  return (
    <div className="flex-1 flex flex-col min-w-0 font-sans">
      <Header onRefresh={loadData} isRefreshing={isRefreshing} />

      <main className="flex-1 p-6 space-y-6 max-w-7xl mx-auto w-full">
        {/* Error Alert Banner */}
        {errorMsg && (
          <div className="p-4 rounded-2xl bg-rose-500/10 border border-rose-500/30 flex flex-col sm:flex-row sm:items-center justify-between gap-3 text-xs text-rose-300">
            <div className="flex items-center gap-2.5">
              <AlertCircle className="w-5 h-5 text-rose-400 shrink-0" />
              <span>{errorMsg}</span>
            </div>
            <button
              onClick={loadData}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-rose-600 hover:bg-rose-500 text-white font-bold transition-colors cursor-pointer self-start sm:self-auto"
            >
              <RotateCcw className="w-3.5 h-3.5" />
              <span>Retry Connection</span>
            </button>
          </div>
        )}

        {/* Top Summary Header */}
        <div className="glass-panel p-6 rounded-3xl flex flex-col sm:flex-row sm:items-center justify-between gap-4 bg-[#0F172A]/70 border border-slate-800">
          <div className="flex items-center gap-4">
            <div className="w-12 h-12 rounded-2xl bg-blue-500/10 border border-blue-500/20 flex items-center justify-center text-blue-400">
              <Users className="w-6 h-6" />
            </div>
            <div>
              <h2 className="text-xl font-bold text-white tracking-tight">
                Registered Buyers & Customers
              </h2>
              <p className="text-xs text-slate-400">
                Track customer accounts, GPS coordinates, and purchase inquiries
              </p>
            </div>
          </div>

          <div className="flex items-center gap-3">
            <div className="px-4 py-2 rounded-2xl bg-slate-900/80 border border-slate-800 text-right">
              <span className="text-[10px] text-slate-400 font-semibold uppercase block">
                Total Buyers
              </span>
              <span className="text-2xl font-black font-mono text-blue-400">
                {buyers.length}
              </span>
            </div>
          </div>
        </div>

        {/* Search & Action Bar */}
        <div className="glass-panel p-4 rounded-2xl flex flex-col sm:flex-row gap-3 items-center justify-between bg-[#0F172A]/70 border border-slate-800">
          <div className="relative w-full sm:w-96">
            <Search className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
            <input
              type="text"
              placeholder="Search by buyer name, phone, or ID..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="w-full pl-10 pr-4 py-2 rounded-xl bg-slate-900/80 border border-slate-700/80 text-xs text-white placeholder-slate-500 focus:outline-none focus:border-blue-500"
            />
          </div>

          <button
            onClick={handleExportCSV}
            className="w-full sm:w-auto px-3.5 py-2 rounded-xl bg-slate-900/90 hover:bg-slate-800 border border-slate-700/80 text-xs text-slate-200 font-semibold flex items-center justify-center gap-1.5 transition-colors cursor-pointer"
          >
            <Download className="w-3.5 h-3.5 text-blue-400" />
            <span>Export Buyers CSV</span>
          </button>
        </div>

        {/* Buyers Data Table */}
        <div className="glass-panel rounded-2xl overflow-hidden border border-slate-800/80 shadow-xl bg-[#0F172A]/70">
          <div className="overflow-x-auto">
            <table className="w-full text-left text-xs">
              <thead className="bg-slate-900/80 border-b border-slate-800 text-slate-400 uppercase tracking-wider font-semibold">
                <tr>
                  <th className="py-3.5 px-4">Buyer Profile</th>
                  <th className="py-3.5 px-4">Contact Phone</th>
                  <th className="py-3.5 px-4">Registered On</th>
                  <th className="py-3.5 px-4">Location (Lat, Lng)</th>
                  <th className="py-3.5 px-4 text-center">Inquiries</th>
                  <th className="py-3.5 px-4 text-right">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60 text-slate-300">
                {loading ? (
                  <tr>
                    <td colSpan={6} className="py-12 text-center text-slate-500">
                      Loading buyers from Firestore...
                    </td>
                  </tr>
                ) : filteredBuyers.length === 0 ? (
                  <tr>
                    <td colSpan={6} className="py-12 text-center text-slate-500">
                      No buyers found matching search criteria.
                    </td>
                  </tr>
                ) : (
                  filteredBuyers.map((buyer) => {
                    const lat = String(buyer.location?.lat ?? "0");
                    const lng = String(buyer.location?.lng ?? "0");
                    const hasCoords = lat !== "0" && lng !== "0" && lat !== "" && lng !== "" && lat !== "undefined" && lng !== "undefined";
                    const userReqs = getUserRequests(buyer);
                    const userInitial = (buyer.name || "BY").slice(0, 2).toUpperCase();

                    return (
                      <tr
                        key={buyer.id}
                        onClick={() => setSelectedUser(buyer)}
                        className="hover:bg-slate-900/50 transition-colors cursor-pointer"
                      >
                        {/* Profile Name & ID */}
                        <td className="py-4 px-4">
                          <div className="flex items-center gap-3">
                            <div className="w-9 h-9 rounded-xl bg-blue-600/15 border border-blue-500/25 flex items-center justify-center font-bold text-blue-400 shrink-0">
                              {userInitial}
                            </div>
                            <div>
                              <span className="font-bold text-white block">
                                {buyer.name || "Anonymous Buyer"}
                              </span>
                              <span className="text-[11px] text-slate-500 font-mono">
                                ID: {buyer.id}
                              </span>
                            </div>
                          </div>
                        </td>

                        {/* Phone */}
                        <td className="py-4 px-4 font-mono text-slate-200">
                          {buyer.phone || "No phone"}
                        </td>

                        {/* Registered date */}
                        <td className="py-4 px-4 text-slate-400 font-mono">
                          {formatDate(buyer.createdAt)}
                        </td>

                        {/* Location */}
                        <td className="py-4 px-4">
                          {hasCoords ? (
                            <a
                              href={`https://www.google.com/maps/search/?api=1&query=${lat},${lng}`}
                              target="_blank"
                              rel="noopener noreferrer"
                              onClick={(e) => e.stopPropagation()}
                              className="inline-flex items-center gap-1 px-2.5 py-1 rounded-md bg-slate-900 border border-slate-800 text-[11px] text-blue-400 hover:text-blue-300 font-mono"
                            >
                              <MapPin className="w-3 h-3 text-rose-400" />
                              <span>{lat.slice(0, 7)}, {lng.slice(0, 7)}</span>
                              <ExternalLink className="w-2.5 h-2.5 ml-1 opacity-60" />
                            </a>
                          ) : (
                            <span className="text-slate-500 text-[11px]">Location not set</span>
                          )}
                        </td>


                        {/* Inquiries */}
                        <td className="py-4 px-4 text-center">
                          <span className="px-2.5 py-1 rounded-lg bg-blue-500/10 text-blue-400 font-bold font-mono border border-blue-500/20">
                            {userReqs.length}
                          </span>
                        </td>

                        {/* Actions */}
                        <td className="py-4 px-4 text-right">
                          <button
                            onClick={() => setSelectedUser(buyer)}
                            className="inline-flex items-center gap-1 px-3 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-200 font-semibold transition-colors cursor-pointer"
                          >
                            <span>Profile</span>
                            <ChevronRight className="w-3.5 h-3.5" />
                          </button>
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

      {/* User Detail Drawer Modal */}
      {selectedUser && (
        <UserDetailModal
          user={selectedUser}
          userRequests={getUserRequests(selectedUser)}
          onClose={() => setSelectedUser(null)}
        />
      )}
    </div>
  );
}

