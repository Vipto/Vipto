"use client";

import { useEffect, useState } from "react";
import { useParams, useRouter } from "next/navigation";
import { Header } from "@/components/header";
import { ProductCard } from "@/components/product-card";
import { ProductModal } from "@/components/product-modal";
import { SellerVerifyToggle } from "@/components/seller-verify-toggle";
import { fetchSellerByPhone } from "@/lib/firebase";
import { Product, SellerWithStats } from "@/lib/types";
import { exportToCSV } from "@/lib/export";
import { useToast } from "@/components/toast";
import {
  Store,
  Phone,
  MapPin,
  Clock,
  Package,
  ArrowLeft,
  ExternalLink,
  AlertCircle,
  Download,
  RotateCcw,
} from "lucide-react";
import Link from "next/link";

export default function SellerDetailPage() {
  const params = useParams();
  const router = useRouter();
  const { toast } = useToast();

  const rawPhone = (params.phone as string) || "";
  const phoneParam = decodeURIComponent(rawPhone).replace(/\s+/g, '+');

  const [seller, setSeller] = useState<SellerWithStats | null>(null);
  const [loading, setLoading] = useState(true);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const [selectedProduct, setSelectedProduct] = useState<Product | null>(null);
  const [activeTab, setActiveTab] = useState<"products">("products");

  async function loadSeller() {
    if (!phoneParam) return;
    try {
      setIsRefreshing(true);
      setErrorMsg(null);
      const data = await fetchSellerByPhone(phoneParam);
      if (!data) {
        setSeller(null);
      } else {
        setSeller(data);
      }
    } catch (error: any) {
      console.error("Error fetching seller details:", error);
      setErrorMsg(error?.message || "Failed to load seller profile. Check internet connection.");
      toast.error("Failed to load seller profile.");
    } finally {
      setLoading(false);
      setIsRefreshing(false);
    }
  }

  useEffect(() => {
    loadSeller();
  }, [phoneParam]);

  function handleExportProducts() {
    if (!seller || !seller.products || seller.products.length === 0) {
      toast.info("No products available to export.");
      return;
    }

    const exportData = seller.products.map((p) => ({
      "Product ID": p.id,
      "Product Name": p.name,
      "Category": p.category,
      "Price (INR)": p.price,
      "Stock Status": p.stockStatus || (p.inStock ? "In Stock" : "Out of Stock"),
      "Quantity": p.quantity || p.qty || 1,
      "Image Count": p.imageCount || (p.imageUrls ? p.imageUrls.length : 1),
      "Created At": p.createdAt,
    }));

    exportToCSV(exportData, `${seller.name.replace(/\s+/g, '_')}_products`);
    toast.success(`Exported ${exportData.length} products to CSV.`);
  }

  if (loading) {
    return (
      <div className="flex-1 flex flex-col font-sans">
        <Header />
        <main className="flex-1 p-6 flex items-center justify-center">
          <div className="text-center space-y-3 text-slate-400">
            <Store className="w-12 h-12 mx-auto animate-pulse text-blue-400" />
            <p className="text-sm font-medium">Loading store profile and catalog...</p>
          </div>
        </main>
      </div>
    );
  }

  if (errorMsg) {
    return (
      <div className="flex-1 flex flex-col font-sans">
        <Header onRefresh={loadSeller} isRefreshing={isRefreshing} />
        <main className="flex-1 p-6 max-w-2xl mx-auto w-full text-center py-16 space-y-4">
          <div className="p-8 rounded-3xl bg-rose-500/10 border border-rose-500/30 text-rose-300 space-y-4">
            <AlertCircle className="w-12 h-12 mx-auto text-rose-400" />
            <h2 className="text-lg font-bold text-white">Connection Error</h2>
            <p className="text-xs text-rose-200">{errorMsg}</p>
            <button
              onClick={loadSeller}
              className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-rose-600 hover:bg-rose-500 text-white font-bold text-xs shadow-lg transition-colors cursor-pointer"
            >
              <RotateCcw className="w-4 h-4" />
              <span>Retry Connection</span>
            </button>
          </div>
        </main>
      </div>
    );
  }

  if (!seller) {
    return (
      <div className="flex-1 flex flex-col font-sans">
        <Header />
        <main className="flex-1 p-6 max-w-4xl mx-auto w-full text-center py-16 space-y-4">
          <AlertCircle className="w-12 h-12 mx-auto text-amber-400" />
          <h2 className="text-lg font-bold text-white">Merchant Account Not Found</h2>
          <p className="text-xs text-slate-400">
            No seller profile with phone number <span className="font-mono text-white bg-slate-800 px-2 py-0.5 rounded">{phoneParam}</span> exists in Firestore.
          </p>
          <Link
            href="/sellers"
            className="inline-flex items-center gap-2 px-4 py-2.5 rounded-xl bg-blue-600 hover:bg-blue-500 text-white font-semibold text-xs transition-colors"
          >
            <ArrowLeft className="w-4 h-4" />
            <span>Return to Sellers Directory</span>
          </Link>
        </main>
      </div>
    );
  }

  const lat = String(seller.location?.lat ?? "0");
  const lng = String(seller.location?.lng ?? "0");
  const hasCoords = lat !== "0" && lng !== "0" && lat !== "" && lng !== "" && lat !== "undefined" && lng !== "undefined";
  const googleMapsUrl = `https://www.google.com/maps/search/?api=1&query=${lat},${lng}`;
  const storeInitial = (seller.name || "ST").slice(0, 2).toUpperCase();

  const productsList = seller.products || [];

  return (
    <div className="flex-1 flex flex-col min-w-0 font-sans">
      <Header onRefresh={loadSeller} isRefreshing={isRefreshing} />

      <main className="flex-1 p-6 space-y-6 max-w-7xl mx-auto w-full">
        {/* Navigation Breadcrumb */}
        <div className="flex items-center gap-2 text-xs text-slate-400">
          <Link href="/sellers" className="hover:text-blue-400 flex items-center gap-1">
            <ArrowLeft className="w-3.5 h-3.5" />
            <span>All Sellers</span>
          </Link>
          <span>/</span>
          <span className="text-white font-semibold">{seller.name}</span>
        </div>

        {/* Store Profile Card */}
        <div className="glass-panel p-6 rounded-3xl border border-slate-800/80 relative overflow-hidden bg-[#0F172A]/80">
          <div className="flex flex-col lg:flex-row lg:items-center justify-between gap-6">
            <div className="flex items-start gap-4">
              <div className="w-16 h-16 rounded-2xl bg-gradient-to-tr from-blue-700 via-[#1E3A8A] to-blue-500 flex items-center justify-center font-black text-2xl text-white shadow-xl shadow-blue-500/20 ring-2 ring-white/10 shrink-0">
                {storeInitial}
              </div>

              <div className="space-y-1.5">
                <div className="flex flex-wrap items-center gap-2.5">
                  <h2 className="text-xl font-bold text-white tracking-tight">
                    {seller.name}
                  </h2>
                  <span className="text-xs px-2.5 py-0.5 rounded-full bg-blue-500/10 text-blue-400 border border-blue-500/20 font-semibold">
                    {seller.category}
                  </span>
                  <SellerVerifyToggle
                    sellerId={seller.id}
                    initialVerified={Boolean(seller.isVerified)}
                    onStatusChange={(newStatus) => {
                      setSeller((prev) => (prev ? { ...prev, isVerified: newStatus } : null));
                    }}
                  />
                </div>
                <p className="text-xs text-slate-400 flex items-center gap-1.5">
                  <MapPin className="w-3.5 h-3.5 text-rose-400 shrink-0" />
                  <span>{seller.address || "Address not provided"}</span>
                </p>
              </div>
            </div>

            {/* Quick Meta Badges */}
            <div className="flex flex-wrap items-center gap-3 text-xs">
              <div className="px-3.5 py-2 rounded-xl bg-slate-900/90 border border-slate-800 flex items-center gap-2">
                <Phone className="w-4 h-4 text-emerald-400" />
                <span className="font-mono text-white font-bold">{seller.phone}</span>
              </div>
              <div className="px-3.5 py-2 rounded-xl bg-slate-900/90 border border-slate-800 flex items-center gap-2">
                <Clock className="w-4 h-4 text-amber-400" />
                <span className="text-slate-300 font-medium">{seller.openHours || "10 AM - 8 PM"}</span>
              </div>
              {hasCoords && (
                <a
                  href={googleMapsUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="px-3.5 py-2 rounded-xl bg-blue-600/10 hover:bg-blue-600/20 border border-blue-500/30 text-blue-400 font-semibold flex items-center gap-1.5 transition-colors"
                >
                  <MapPin className="w-3.5 h-3.5" />
                  <span>GPS Map</span>
                  <ExternalLink className="w-3 h-3" />
                </a>
              )}
            </div>
          </div>

          {/* Quick Metrics Bar */}
          <div className="grid grid-cols-2 sm:grid-cols-4 gap-3 mt-6 pt-6 border-t border-slate-800/80">
            <div>
              <span className="text-[11px] text-slate-400 font-semibold uppercase">Listed Products</span>
              <p className="text-2xl font-black font-mono text-white mt-0.5">{productsList.length}</p>
            </div>
            <div>
              <span className="text-[11px] text-slate-400 font-semibold uppercase">Total Inquiries</span>
              <p className="text-2xl font-black font-mono text-white mt-0.5">{seller.totalRequests}</p>
            </div>
            <div>
              <span className="text-[11px] text-slate-400 font-semibold uppercase">Confirmed Orders</span>
              <p className="text-2xl font-black font-mono text-[#10B981] mt-0.5">{seller.confirmedRequests}</p>
            </div>
            <div>
              <span className="text-[11px] text-slate-400 font-semibold uppercase">Pending Requests</span>
              <p className="text-2xl font-black font-mono text-amber-400 mt-0.5">{seller.pendingRequests}</p>
            </div>
          </div>
        </div>

        {/* Uploaded Products Section */}
        <div className="space-y-4">
          <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div>
              <h3 className="text-sm font-bold text-white flex items-center gap-2">
                <Package className="w-4 h-4 text-blue-400" />
                <span>Products Uploaded by {seller.name}</span>
                <span className="text-xs font-mono font-normal text-slate-400">({productsList.length})</span>
              </h3>
              <p className="text-xs text-slate-400">
                Inspect items, multi-image galleries, and manage listing status
              </p>
            </div>

            {productsList.length > 0 && (
              <button
                onClick={handleExportProducts}
                className="px-3.5 py-2 rounded-xl bg-slate-900/90 hover:bg-slate-800 border border-slate-700/80 text-slate-200 text-xs font-semibold flex items-center gap-2 transition-colors cursor-pointer"
              >
                <Download className="w-3.5 h-3.5 text-blue-400" />
                <span>Export Products CSV</span>
              </button>
            )}
          </div>

          {productsList.length === 0 ? (
            <div className="glass-panel p-12 rounded-2xl text-center space-y-3 bg-[#0F172A]/50">
              <Package className="w-12 h-12 mx-auto text-slate-600" />
              <h4 className="text-sm font-bold text-white">No Products Uploaded Yet</h4>
              <p className="text-xs text-slate-400 max-w-sm mx-auto">
                This seller has not uploaded any product catalog items from the Vipto Seller App.
              </p>
            </div>
          ) : (
            <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 gap-4">
              {productsList.map((product) => (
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
          setSeller((prev) => {
            if (!prev) return null;
            const updatedProducts = (prev.products || []).filter((p) => p.id !== id);
            return {
              ...prev,
              products: updatedProducts,
              productCount: updatedProducts.length,
            };
          });
        }}
      />
    </div>
  );
}

