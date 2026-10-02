"use client";

import { useEffect, useState } from "react";
import { Header } from "@/components/header";
import { StatCard } from "@/components/stat-card";
import { ProductCard } from "@/components/product-card";
import { ProductModal } from "@/components/product-modal";
import { SellerVerifyToggle } from "@/components/seller-verify-toggle";
import {
  fetchBuyers,
  fetchSellers,
  fetchAllProducts,
  fetchAllRequests,
} from "@/lib/firebase";
import { User, Product, RequestItem, SellerWithStats } from "@/lib/types";
import { useToast } from "@/components/toast";
import {
  Users,
  Store,
  Package,
  Radio,
  Clock,
  ArrowUpRight,
  AlertTriangle,
  RotateCcw,
  AlertCircle,
  ExternalLink,
} from "lucide-react";
import { timeAgo } from "@/lib/utils";
import Link from "next/link";

export default function DashboardOverviewPage() {
  const { toast } = useToast();
  const [buyers, setBuyers] = useState<User[]>([]);
  const [sellers, setSellers] = useState<SellerWithStats[]>([]);
  const [products, setProducts] = useState<Product[]>([]);
  const [requests, setRequests] = useState<RequestItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const [selectedProduct, setSelectedProduct] = useState<Product | null>(null);

  async function loadAllData() {
    try {
      setIsRefreshing(true);
      setErrorMsg(null);
      const [buyersData, sellersData, productsData, requestsData] =
        await Promise.all([
          fetchBuyers(),
          fetchSellers(),
          fetchAllProducts(),
          fetchAllRequests(),
        ]);

      setBuyers(buyersData);
      setSellers(sellersData);
      setProducts(productsData);
      setRequests(requestsData);
    } catch (error: any) {
      console.error("Failed to load dashboard overview data:", error);
      setErrorMsg(error?.message || "Failed to load marketplace metrics. Check database connection.");
      toast.error("Failed to refresh dashboard.");
    } finally {
      setLoading(false);
      setIsRefreshing(false);
    }
  }

  useEffect(() => {
    loadAllData();
  }, []);

  // Compute stats
  const totalVerifiedSellers = sellers.filter((s) => s.isVerified).length;
  const verifiedRate =
    sellers.length > 0
      ? Math.round((totalVerifiedSellers / sellers.length) * 100)
      : 0;

  const pendingRequests = requests.filter((r) => r.status === "pending").length;
  const confirmedRequests = requests.filter((r) => r.status === "confirmed").length;
  const conversionRate =
    requests.length > 0
      ? Math.round((confirmedRequests / requests.length) * 100)
      : 0;

  const unverifiedSellers = sellers.filter((s) => !s.isVerified);

  return (
    <div className="flex-1 flex flex-col min-w-0 font-sans">
      <Header onRefresh={loadAllData} isRefreshing={isRefreshing} />

      <main className="flex-1 p-6 space-y-6 max-w-7xl mx-auto w-full">
        {/* Error Alert Banner */}
        {errorMsg && (
          <div className="p-4 rounded-2xl bg-rose-500/10 border border-rose-500/30 flex flex-col sm:flex-row sm:items-center justify-between gap-3 text-xs text-rose-300">
            <div className="flex items-center gap-2.5">
              <AlertCircle className="w-5 h-5 text-rose-400 shrink-0" />
              <span>{errorMsg}</span>
            </div>
            <button
              onClick={loadAllData}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-rose-600 hover:bg-rose-500 text-white font-bold transition-colors cursor-pointer self-start sm:self-auto"
            >
              <RotateCcw className="w-3.5 h-3.5" />
              <span>Retry Connection</span>
            </button>
          </div>
        )}

        {/* Top KPI Cards */}
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          <StatCard
            title="Total Buyers"
            value={buyers.length}
            subtitle="Registered Customer Base"
            icon={Users}
            color="blue"
            trend="+12% active"
          />
          <StatCard
            title="Registered Sellers"
            value={sellers.length}
            subtitle={`${totalVerifiedSellers} Verified (${verifiedRate}%)`}
            icon={Store}
            color="indigo"
            trend={`${unverifiedSellers.length} pending`}
            trendPositive={unverifiedSellers.length === 0}
          />
          <StatCard
            title="Active Products"
            value={products.length}
            subtitle={`Across ${sellers.length} stores`}
            icon={Package}
            color="emerald"
            trend="Live in Catalog"
          />
          <StatCard
            title="Total Inquiries"
            value={requests.length}
            subtitle={`${confirmedRequests} Confirmed (${conversionRate}%)`}
            icon={Radio}
            color="amber"
            trend={`${pendingRequests} Pending action`}
            trendPositive={pendingRequests === 0}
          />
        </div>

        {/* Action Attention Center */}
        {(unverifiedSellers.length > 0 || pendingRequests > 0) && (
          <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
            {unverifiedSellers.length > 0 && (
              <div className="glass-panel p-4 rounded-2xl border-l-4 border-l-amber-500 flex items-center justify-between bg-[#0F172A]/70 border border-slate-800">
                <div className="flex items-center gap-3">
                  <div className="w-9 h-9 rounded-xl bg-amber-500/10 text-amber-400 flex items-center justify-center shrink-0">
                    <AlertTriangle className="w-5 h-5" />
                  </div>
                  <div>
                    <h4 className="text-sm font-bold text-white">
                      <span className="font-mono">{unverifiedSellers.length}</span> Sellers Awaiting Verification
                    </h4>
                    <p className="text-xs text-slate-400">
                      Approve legitimate merchants to display badges to buyers
                    </p>
                  </div>
                </div>
                <Link
                  href="/sellers"
                  className="px-3 py-1.5 rounded-lg bg-amber-500/10 hover:bg-amber-500/20 text-amber-300 text-xs font-semibold border border-amber-500/30 transition-colors"
                >
                  Review
                </Link>
              </div>
            )}

            {pendingRequests > 0 && (
              <div className="glass-panel p-4 rounded-2xl border-l-4 border-l-blue-500 flex items-center justify-between bg-[#0F172A]/70 border border-slate-800">
                <div className="flex items-center gap-3">
                  <div className="w-9 h-9 rounded-xl bg-blue-500/10 text-blue-400 flex items-center justify-center shrink-0">
                    <Clock className="w-5 h-5" />
                  </div>
                  <div>
                    <h4 className="text-sm font-bold text-white">
                      <span className="font-mono">{pendingRequests}</span> Live Inquiries In Flight
                    </h4>
                    <p className="text-xs text-slate-400">
                      Active customer purchase requests awaiting seller responses
                    </p>
                  </div>
                </div>
                <Link
                  href="/requests"
                  className="px-3 py-1.5 rounded-lg bg-blue-500/10 hover:bg-blue-500/20 text-blue-300 text-xs font-semibold border border-blue-500/30 transition-colors"
                >
                  Live Stream
                </Link>
              </div>
            )}
          </div>
        )}

        {/* Two Columns: Recent Sellers & Recent Live Inquiries */}
        <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
          {/* Recent Sellers (2 Cols) */}
          <div className="lg:col-span-2 glass-panel p-5 rounded-2xl space-y-4 bg-[#0F172A]/70 border border-slate-800">
            <div className="flex items-center justify-between">
              <div>
                <h3 className="text-sm font-bold text-white tracking-tight flex items-center gap-2">
                  <Store className="w-4 h-4 text-blue-400" />
                  <span>Featured Merchants & Stores</span>
                </h3>
                <p className="text-xs text-slate-400">
                  Manage store verification and inventory status
                </p>
              </div>
              <Link
                href="/sellers"
                className="text-xs font-semibold text-blue-400 hover:text-blue-300 flex items-center gap-1"
              >
                <span>View All ({sellers.length})</span>
                <ArrowUpRight className="w-3.5 h-3.5" />
              </Link>
            </div>

            {loading ? (
              <div className="py-12 text-center text-xs text-slate-500">
                Loading sellers from Firestore...
              </div>
            ) : sellers.length === 0 ? (
              <div className="py-12 text-center text-xs text-slate-500">
                No registered sellers found in database.
              </div>
            ) : (
              <div className="space-y-2.5">
                {sellers.slice(0, 5).map((seller) => (
                  <div
                    key={seller.id}
                    className="p-3.5 rounded-xl bg-slate-900/60 hover:bg-slate-900/90 border border-slate-800/80 transition-all flex items-center justify-between gap-4"
                  >
                    <div className="flex items-center gap-3 min-w-0">
                      <div className="w-10 h-10 rounded-xl bg-gradient-to-tr from-blue-700 to-indigo-700 border border-blue-500/30 flex items-center justify-center font-bold text-white shrink-0">
                        {(seller.name || "ST").slice(0, 2).toUpperCase()}
                      </div>

                      <div className="min-w-0">
                        <div className="flex items-center gap-2">
                          <Link
                            href={`/sellers/${seller.phone}`}
                            className="font-bold text-white text-xs hover:text-blue-400 truncate"
                          >
                            {seller.name}
                          </Link>
                          <span className="text-[10px] px-1.5 py-0.2 rounded bg-slate-800 text-slate-400 border border-slate-700">
                            {seller.category}
                          </span>
                        </div>
                        <p className="text-[11px] text-slate-400 truncate mt-0.5">
                          {seller.address || "Address not provided"} &bull;{" "}
                          <span className="font-mono text-slate-300">{seller.phone}</span>
                        </p>
                      </div>
                    </div>

                    <div className="flex items-center gap-3 shrink-0">
                      <div className="text-right hidden sm:block">
                        <span className="text-xs font-bold font-mono text-white block">
                          {seller.productCount} Products
                        </span>
                        <span className="text-[10px] text-[#10B981] font-semibold font-mono">
                          {seller.confirmedRequests} Orders
                        </span>
                      </div>

                      <SellerVerifyToggle
                        sellerId={seller.id}
                        initialVerified={Boolean(seller.isVerified)}
                        onStatusChange={(status) => {
                          setSellers((prev) =>
                            prev.map((s) =>
                              s.id === seller.id ? { ...s, isVerified: status } : s
                            )
                          );
                        }}
                      />

                      <Link
                        href={`/sellers/${seller.phone}`}
                        className="p-2 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-300 hover:text-white transition-colors cursor-pointer"
                        title="Inspect Store"
                      >
                        <ExternalLink className="w-3.5 h-3.5" />
                      </Link>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>

          {/* Recent Live Inquiries (1 Col) */}
          <div className="glass-panel p-5 rounded-2xl space-y-4 bg-[#0F172A]/70 border border-slate-800">
            <div className="flex items-center justify-between">
              <div>
                <h3 className="text-sm font-bold text-white tracking-tight flex items-center gap-2">
                  <Radio className="w-4 h-4 text-amber-400" />
                  <span>Recent Inquiries</span>
                </h3>
                <p className="text-xs text-slate-400">Live order pipeline</p>
              </div>
              <Link
                href="/requests"
                className="text-xs font-semibold text-amber-400 hover:text-amber-300 flex items-center gap-1"
              >
                <span>Live ({requests.length})</span>
                <ArrowUpRight className="w-3.5 h-3.5" />
              </Link>
            </div>

            {loading ? (
              <div className="py-12 text-center text-xs text-slate-500">
                Loading requests...
              </div>
            ) : requests.length === 0 ? (
              <div className="py-12 text-center text-xs text-slate-500">
                No customer inquiries yet.
              </div>
            ) : (
              <div className="space-y-3">
                {requests.slice(0, 5).map((req) => (
                  <div
                    key={req.id}
                    className="p-3 rounded-xl bg-slate-900/60 border border-slate-800/80 space-y-2 text-xs"
                  >
                    <div className="flex items-center justify-between">
                      <span className="font-bold text-white truncate max-w-[140px]">
                        {req.productName}
                      </span>
                      <span
                        className={`px-2 py-0.5 rounded-full text-[10px] font-semibold uppercase font-mono ${
                          req.status === "confirmed"
                            ? "bg-emerald-500/10 text-[#10B981] border border-emerald-500/20"
                            : req.status === "rejected"
                            ? "bg-rose-500/10 text-rose-400 border border-rose-500/20"
                            : "bg-amber-500/10 text-amber-400 border border-amber-500/20"
                        }`}
                      >
                        {req.status}
                      </span>
                    </div>

                    <div className="flex items-center justify-between text-[11px] text-slate-400">
                      <span className="font-mono">Buyer: {req.buyerPhone || "App User"}</span>
                      <span className="font-mono">{timeAgo(req.createdAt)}</span>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>

        {/* Recently Listed Products Gallery */}
        <div className="glass-panel p-5 rounded-2xl space-y-4 bg-[#0F172A]/70 border border-slate-800">
          <div className="flex items-center justify-between">
            <div>
              <h3 className="text-sm font-bold text-white tracking-tight flex items-center gap-2">
                <Package className="w-4 h-4 text-[#10B981]" />
                <span>Recently Listed Products</span>
              </h3>
              <p className="text-xs text-slate-400">
                Newly uploaded merchant items across the platform
              </p>
            </div>
            <Link
              href="/products"
              className="text-xs font-semibold text-emerald-400 hover:text-emerald-300 flex items-center gap-1"
            >
              <span>Explore All ({products.length})</span>
              <ArrowUpRight className="w-3.5 h-3.5" />
            </Link>
          </div>

          {loading ? (
            <div className="py-12 text-center text-xs text-slate-500">
              Loading catalog...
            </div>
          ) : products.length === 0 ? (
            <div className="py-12 text-center text-xs text-slate-500">
              No products listed in catalog.
            </div>
          ) : (
            <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 gap-4">
              {products.slice(0, 5).map((product) => (
                <ProductCard
                  key={product.id}
                  product={product}
                  onClick={(p) => setSelectedProduct(p)}
                />
              ))}
            </div>
          )}
        </div>
      </main>

      {/* Product Detail Inspector Modal */}
      <ProductModal
        product={selectedProduct}
        onClose={() => setSelectedProduct(null)}
        onProductDeleted={(id) => {
          setProducts((prev) => prev.filter((p) => p.id !== id));
        }}
      />
    </div>
  );
}

