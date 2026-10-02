"use client";

import { useEffect, useState } from "react";
import { Header } from "@/components/header";
import { ProductCard } from "@/components/product-card";
import { ProductModal } from "@/components/product-modal";
import { fetchAllProducts } from "@/lib/firebase";
import { Product } from "@/lib/types";
import { exportToCSV } from "@/lib/export";
import { useToast } from "@/components/toast";
import {
  Package,
  Search,
  LayoutGrid,
  List,
  Store,
  AlertTriangle,
  Layers,
  Download,
  RotateCcw,
  AlertCircle,
} from "lucide-react";
import { formatCurrency, formatDate, getCategoryBadge } from "@/lib/utils";
import Link from "next/link";

export default function GlobalProductsPage() {
  const { toast } = useToast();
  const [products, setProducts] = useState<Product[]>([]);
  const [loading, setLoading] = useState(true);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const [search, setSearch] = useState("");
  const [categoryFilter, setCategoryFilter] = useState("all");
  const [stockFilter, setStockFilter] = useState<"all" | "in_stock" | "low" | "out_of_stock">("all");
  const [viewMode, setViewMode] = useState<"grid" | "table">("grid");
  const [selectedProduct, setSelectedProduct] = useState<Product | null>(null);

  async function loadProducts() {
    try {
      setIsRefreshing(true);
      setErrorMsg(null);
      const data = await fetchAllProducts();
      setProducts(data);
    } catch (error: any) {
      console.error("Error loading products:", error);
      setErrorMsg(error?.message || "Failed to load product catalog. Please check your network.");
      toast.error("Failed to load products.");
    } finally {
      setLoading(false);
      setIsRefreshing(false);
    }
  }

  useEffect(() => {
    loadProducts();
  }, []);

  function handleExportCSV() {
    if (products.length === 0) {
      toast.info("No products to export.");
      return;
    }

    const exportData = products.map((p) => ({
      "Product ID": p.id,
      "Product Name": p.name,
      "Category": p.category,
      "Price (INR)": p.price,
      "Stock Status": p.stockStatus || (p.inStock ? "In Stock" : "Out of Stock"),
      "Stock Quantity": p.quantity ?? p.qty ?? 1,
      "Seller ID": p.shopId,
      "Image Count": p.imageCount || (p.imageUrls ? p.imageUrls.length : 1),
      "Created At": p.createdAt,
    }));

    exportToCSV(exportData, "vipto_products_catalog");
    toast.success(`Exported ${exportData.length} products to CSV.`);
  }

  const categories = Array.from(
    new Set(products.map((p) => p.category || "General").filter(Boolean))
  );

  const filteredProducts = products.filter((p) => {
    const q = search.toLowerCase();
    const matchesSearch =
      p.name.toLowerCase().includes(q) ||
      (p.description || "").toLowerCase().includes(q) ||
      p.shopId.toLowerCase().includes(q) ||
      (p.category || "").toLowerCase().includes(q);

    const matchesCategory =
      categoryFilter === "all" || p.category === categoryFilter;

    const qty = p.quantity ?? p.qty ?? 1;
    let matchesStock = true;
    if (stockFilter === "in_stock") matchesStock = qty > 3;
    if (stockFilter === "low") matchesStock = qty > 0 && qty <= 3;
    if (stockFilter === "out_of_stock") matchesStock = qty <= 0 || p.stockStatus === "out_of_stock";

    return matchesSearch && matchesCategory && matchesStock;
  });

  const lowStockCount = products.filter((p) => {
    const q = p.quantity ?? p.qty ?? 1;
    return q > 0 && q <= 3;
  }).length;

  const outOfStockCount = products.filter((p) => {
    const q = p.quantity ?? p.qty ?? 1;
    return q <= 0 || p.stockStatus === "out_of_stock";
  }).length;

  return (
    <div className="flex-1 flex flex-col min-w-0 font-sans">
      <Header onRefresh={loadProducts} isRefreshing={isRefreshing} />

      <main className="flex-1 p-6 space-y-6 max-w-7xl mx-auto w-full">
        {/* Error Alert Banner */}
        {errorMsg && (
          <div className="p-4 rounded-2xl bg-rose-500/10 border border-rose-500/30 flex flex-col sm:flex-row sm:items-center justify-between gap-3 text-xs text-rose-300">
            <div className="flex items-center gap-2.5">
              <AlertCircle className="w-5 h-5 text-rose-400 shrink-0" />
              <span>{errorMsg}</span>
            </div>
            <button
              onClick={loadProducts}
              className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-rose-600 hover:bg-rose-500 text-white font-bold transition-colors cursor-pointer self-start sm:self-auto"
            >
              <RotateCcw className="w-3.5 h-3.5" />
              <span>Retry Connection</span>
            </button>
          </div>
        )}

        {/* Top Summary Metrics */}
        <div className="grid grid-cols-1 sm:grid-cols-4 gap-4">
          <div className="glass-panel p-4 rounded-2xl flex items-center justify-between bg-[#0F172A]/70 border border-slate-800">
            <div>
              <span className="text-xs font-semibold text-slate-400 uppercase">Total Catalog</span>
              <h3 className="text-2xl font-black font-mono text-white mt-1">{products.length}</h3>
            </div>
            <div className="w-10 h-10 rounded-xl bg-emerald-500/10 border border-emerald-500/20 flex items-center justify-center text-[#10B981]">
              <Package className="w-5 h-5" />
            </div>
          </div>

          <div className="glass-panel p-4 rounded-2xl flex items-center justify-between bg-[#0F172A]/70 border border-slate-800">
            <div>
              <span className="text-xs font-semibold text-slate-400 uppercase">Categories</span>
              <h3 className="text-2xl font-black font-mono text-blue-400 mt-1">{categories.length}</h3>
            </div>
            <div className="w-10 h-10 rounded-xl bg-blue-500/10 border border-blue-500/20 flex items-center justify-center text-blue-400">
              <Layers className="w-5 h-5" />
            </div>
          </div>

          <div className="glass-panel p-4 rounded-2xl flex items-center justify-between bg-[#0F172A]/70 border border-slate-800">
            <div>
              <span className="text-xs font-semibold text-slate-400 uppercase">Low Stock</span>
              <h3 className="text-2xl font-black font-mono text-amber-400 mt-1">{lowStockCount}</h3>
            </div>
            <div className="w-10 h-10 rounded-xl bg-amber-500/10 border border-amber-500/20 flex items-center justify-center text-amber-400">
              <AlertTriangle className="w-5 h-5" />
            </div>
          </div>

          <div className="glass-panel p-4 rounded-2xl flex items-center justify-between bg-[#0F172A]/70 border border-slate-800">
            <div>
              <span className="text-xs font-semibold text-slate-400 uppercase">Out of Stock</span>
              <h3 className="text-2xl font-black font-mono text-rose-400 mt-1">{outOfStockCount}</h3>
            </div>
            <div className="w-10 h-10 rounded-xl bg-rose-500/10 border border-rose-500/20 flex items-center justify-center text-rose-400">
              <Package className="w-5 h-5" />
            </div>
          </div>
        </div>

        {/* Filters Bar */}
        <div className="glass-panel p-4 rounded-2xl flex flex-col lg:flex-row gap-3 items-center justify-between bg-[#0F172A]/70 border border-slate-800">
          <div className="relative w-full lg:w-80">
            <Search className="w-4 h-4 text-slate-500 absolute left-3.5 top-1/2 -translate-y-1/2" />
            <input
              type="text"
              placeholder="Search products by title, seller, category..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="w-full pl-10 pr-4 py-2 rounded-xl bg-slate-900/80 border border-slate-700/80 text-xs text-white placeholder-slate-500 focus:outline-none focus:border-blue-500"
            />
          </div>

          <div className="flex flex-wrap items-center gap-2.5 w-full lg:w-auto justify-start lg:justify-end">
            {/* Stock filters */}
            <div className="flex items-center rounded-xl bg-slate-900/80 border border-slate-800 p-1 text-xs">
              <button
                onClick={() => setStockFilter("all")}
                className={`px-3 py-1 rounded-lg font-medium transition-all cursor-pointer ${
                  stockFilter === "all" ? "bg-blue-600 text-white shadow-sm" : "text-slate-400 hover:text-white"
                }`}
              >
                All
              </button>
              <button
                onClick={() => setStockFilter("in_stock")}
                className={`px-3 py-1 rounded-lg font-medium transition-all cursor-pointer ${
                  stockFilter === "in_stock" ? "bg-emerald-600 text-white shadow-sm" : "text-slate-400 hover:text-white"
                }`}
              >
                In Stock
              </button>
              <button
                onClick={() => setStockFilter("low")}
                className={`px-3 py-1 rounded-lg font-medium transition-all cursor-pointer ${
                  stockFilter === "low" ? "bg-amber-600 text-white shadow-sm" : "text-slate-400 hover:text-white"
                }`}
              >
                Low ({lowStockCount})
              </button>
              <button
                onClick={() => setStockFilter("out_of_stock")}
                className={`px-3 py-1 rounded-lg font-medium transition-all cursor-pointer ${
                  stockFilter === "out_of_stock" ? "bg-rose-600 text-white shadow-sm" : "text-slate-400 hover:text-white"
                }`}
              >
                Out ({outOfStockCount})
              </button>
            </div>

            {/* Category dropdown */}
            {categories.length > 0 && (
              <select
                value={categoryFilter}
                onChange={(e) => setCategoryFilter(e.target.value)}
                className="px-3 py-2 rounded-xl bg-slate-900/80 border border-slate-800 text-xs text-slate-300 focus:outline-none focus:border-blue-500 cursor-pointer"
              >
                <option value="all">All Categories ({categories.length})</option>
                {categories.map((c) => (
                  <option key={c} value={c}>
                    {c}
                  </option>
                ))}
              </select>
            )}

            {/* View Mode Toggle */}
            <div className="flex items-center rounded-xl bg-slate-900/80 border border-slate-800 p-1">
              <button
                onClick={() => setViewMode("grid")}
                className={`p-1.5 rounded-lg transition-all cursor-pointer ${
                  viewMode === "grid" ? "bg-blue-600 text-white" : "text-slate-400 hover:text-white"
                }`}
                title="Grid View"
              >
                <LayoutGrid className="w-4 h-4" />
              </button>
              <button
                onClick={() => setViewMode("table")}
                className={`p-1.5 rounded-lg transition-all cursor-pointer ${
                  viewMode === "table" ? "bg-blue-600 text-white" : "text-slate-400 hover:text-white"
                }`}
                title="Table View"
              >
                <List className="w-4 h-4" />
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

        {/* Product Catalog View */}
        {loading ? (
          <div className="py-20 text-center text-xs text-slate-500">
            Loading products catalog from Firestore...
          </div>
        ) : filteredProducts.length === 0 ? (
          <div className="glass-panel p-16 rounded-2xl text-center space-y-3 bg-[#0F172A]/70">
            <Package className="w-12 h-12 mx-auto text-slate-600" />
            <h4 className="text-sm font-bold text-white">No Products Matching Criteria</h4>
            <p className="text-xs text-slate-400">
              Try adjusting your search terms or stock filters.
            </p>
          </div>
        ) : viewMode === "grid" ? (
          /* Grid View */
          <div className="grid grid-cols-2 sm:grid-cols-3 md:grid-cols-4 lg:grid-cols-5 gap-4">
            {filteredProducts.map((product) => (
              <ProductCard
                key={product.id}
                product={product}
                onClick={(p) => setSelectedProduct(p)}
              />
            ))}
          </div>
        ) : (
          /* Table View */
          <div className="glass-panel rounded-2xl overflow-hidden border border-slate-800/80 shadow-xl bg-[#0F172A]/70">
            <div className="overflow-x-auto">
              <table className="w-full text-left text-xs">
                <thead className="bg-slate-900/80 border-b border-slate-800 text-slate-400 uppercase tracking-wider font-semibold">
                  <tr>
                    <th className="py-3.5 px-4">Item & Preview</th>
                    <th className="py-3.5 px-4">Category</th>
                    <th className="py-3.5 px-4">Price</th>
                    <th className="py-3.5 px-4">Stock</th>
                    <th className="py-3.5 px-4">Seller Store</th>
                    <th className="py-3.5 px-4">Listed Date</th>
                    <th className="py-3.5 px-4 text-right">Actions</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-slate-800/60 text-slate-300">
                  {filteredProducts.map((product) => {
                    const catBadge = getCategoryBadge(product.category);
                    const mainImg =
                      (product.imageUrls && product.imageUrls[0]) ||
                      product.imageUrl;

                    return (
                      <tr
                        key={product.id}
                        onClick={() => setSelectedProduct(product)}
                        className="hover:bg-slate-900/50 transition-colors cursor-pointer"
                      >
                        {/* Title & Preview */}
                        <td className="py-3 px-4">
                          <div className="flex items-center gap-3">
                            <div className="w-11 h-11 rounded-lg bg-slate-950 border border-slate-800 overflow-hidden shrink-0 flex items-center justify-center">
                              {mainImg ? (
                                <img
                                  src={mainImg}
                                  alt={product.name}
                                  className="w-full h-full object-cover"
                                />
                              ) : (
                                <Package className="w-5 h-5 text-slate-600" />
                              )}
                            </div>
                            <div className="min-w-0">
                              <span className="font-bold text-white block truncate max-w-xs">
                                {product.name || "Untitled"}
                              </span>
                              <span className="text-[11px] text-slate-500 font-mono">
                                ID: {product.id}
                              </span>
                            </div>
                          </div>
                        </td>

                        {/* Category */}
                        <td className="py-3 px-4">
                          <span
                            className={`px-2 py-0.5 rounded-md text-[10px] font-semibold uppercase border ${catBadge.bg} ${catBadge.text} ${catBadge.border}`}
                          >
                            {product.category || "General"}
                          </span>
                        </td>

                        {/* Price */}
                        <td className="py-3 px-4 font-bold text-[#10B981] text-sm font-mono">
                          {formatCurrency(product.price)}
                        </td>

                        {/* Stock */}
                        <td className="py-3 px-4">
                          <span
                            className={`font-semibold font-mono ${
                              product.stockStatus === "out_of_stock"
                                ? "text-rose-400"
                                : product.stockStatus === "low"
                                ? "text-amber-400"
                                : "text-slate-300"
                            }`}
                          >
                            {product.quantity ?? product.qty ?? 1} Units
                          </span>
                        </td>

                        {/* Seller */}
                        <td className="py-3 px-4">
                          <Link
                            href={`/sellers/${product.shopId}`}
                            onClick={(e) => e.stopPropagation()}
                            className="text-blue-400 hover:underline flex items-center gap-1 font-mono"
                          >
                            <Store className="w-3 h-3" />
                            <span>{product.shopId}</span>
                          </Link>
                        </td>

                        {/* Date */}
                        <td className="py-3 px-4 text-slate-400 font-mono">
                          {formatDate(product.createdAt || "")}
                        </td>

                        {/* Actions */}
                        <td className="py-3 px-4 text-right">
                          <button
                            onClick={(e) => {
                              e.stopPropagation();
                              setSelectedProduct(product);
                            }}
                            className="px-3 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-200 font-semibold text-xs cursor-pointer"
                          >
                            Inspect
                          </button>
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          </div>
        )}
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

