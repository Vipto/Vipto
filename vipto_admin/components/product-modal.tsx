"use client";

import { useState } from "react";
import { Product } from "@/lib/types";
import {
  X,
  Trash2,
  ExternalLink,
  Store,
  Tag,
  Clock,
  Layers,
  CheckCircle,
  AlertCircle,
  Package,
} from "lucide-react";
import { formatCurrency, formatDate, getCategoryBadge } from "@/lib/utils";
import Link from "next/link";
import { toast } from "@/components/toast";

interface ProductModalProps {
  product: Product | null;
  onClose: () => void;
  onProductDeleted?: (id: string) => void;
}

export function ProductModal({
  product,
  onClose,
  onProductDeleted,
}: ProductModalProps) {
  const [selectedImage, setSelectedImage] = useState<string>("");
  const [isDeleting, setIsDeleting] = useState(false);
  const [showConfirmDelete, setShowConfirmDelete] = useState(false);

  if (!product) return null;

  const images =
    product.imageUrls && product.imageUrls.length > 0
      ? product.imageUrls
      : product.imageUrl
      ? [product.imageUrl]
      : [];

  const activeImg = selectedImage || images[0] || "";
  const catBadge = getCategoryBadge(product.category);

  async function executeDelete() {
    if (!product) return;
    setIsDeleting(true);
    try {
      const res = await fetch(`/api/products/${product.id}`, {
        method: "DELETE",
      });

      if (!res.ok) throw new Error("Delete failed");

      toast.success(
        "Product Deleted",
        `"${product.name}" has been removed from catalog.`
      );
      if (onProductDeleted) onProductDeleted(product.id);
      onClose();
    } catch (error) {
      toast.error("Failed to delete product", "Please check your connection.");
    } finally {
      setIsDeleting(false);
      setShowConfirmDelete(false);
    }
  }

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/80 backdrop-blur-sm animate-fade-in font-sans">
      <div
        className="glass-panel w-full max-w-3xl rounded-3xl overflow-hidden shadow-2xl border border-slate-700/60 max-h-[90vh] flex flex-col relative"
        onClick={(e) => e.stopPropagation()}
      >
        {/* Custom Confirmation Dialog Overlay */}
        {showConfirmDelete && (
          <div className="absolute inset-0 z-30 bg-black/85 backdrop-blur-md flex items-center justify-center p-6 animate-fade-in">
            <div className="glass-panel p-6 rounded-2xl max-w-sm w-full border border-rose-500/30 text-center space-y-4">
              <div className="w-12 h-12 rounded-2xl bg-rose-500/10 border border-rose-500/20 text-rose-400 flex items-center justify-center mx-auto">
                <Trash2 className="w-6 h-6" />
              </div>
              <div>
                <h3 className="text-base font-bold text-white">Delete Product?</h3>
                <p className="text-xs text-slate-400 mt-1">
                  Are you sure you want to remove <span className="text-white font-semibold">"{product.name}"</span>? This cannot be undone.
                </p>
              </div>
              <div className="flex gap-2">
                <button
                  onClick={() => setShowConfirmDelete(false)}
                  disabled={isDeleting}
                  className="flex-1 py-2 px-3 rounded-xl bg-slate-800 hover:bg-slate-700 text-xs font-semibold text-slate-200"
                >
                  Cancel
                </button>
                <button
                  onClick={executeDelete}
                  disabled={isDeleting}
                  className="flex-1 py-2 px-3 rounded-xl bg-rose-600 hover:bg-rose-500 text-xs font-bold text-white shadow-lg shadow-rose-600/30"
                >
                  {isDeleting ? "Deleting..." : "Confirm Delete"}
                </button>
              </div>
            </div>
          </div>
        )}

        {/* Header */}
        <div className="px-6 py-4 border-b border-slate-800 flex items-center justify-between bg-slate-900/60">
          <div className="flex items-center gap-2.5">
            <div className="w-8 h-8 rounded-lg bg-blue-500/10 border border-blue-500/20 flex items-center justify-center text-blue-400">
              <Package className="w-4 h-4" />
            </div>
            <h2 className="text-sm font-bold text-white truncate max-w-md">
              {product.name || "Untitled Product"}
            </h2>
          </div>
          <button
            onClick={onClose}
            className="p-1.5 rounded-lg hover:bg-slate-800 text-slate-400 hover:text-white transition-colors"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Content Body */}
        <div className="p-6 overflow-y-auto space-y-6">
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
            {/* Image Gallery */}
            <div className="space-y-3">
              <div className="aspect-square w-full rounded-2xl bg-slate-950 border border-slate-800 overflow-hidden flex items-center justify-center relative">
                {activeImg ? (
                  <img
                    src={activeImg}
                    alt={product.name}
                    className="w-full h-full object-contain p-2"
                  />
                ) : (
                  <div className="text-center p-6 text-slate-500">
                    <Package className="w-12 h-12 mx-auto mb-2 opacity-40" />
                    <p className="text-xs font-medium">No preview image available</p>
                  </div>
                )}

                <div className="absolute top-3 right-3 px-2 py-0.5 rounded-md bg-black/60 backdrop-blur-md text-[11px] font-bold text-white border border-white/10 font-mono">
                  {images.length} {images.length === 1 ? "Image" : "Images"}
                </div>
              </div>

              {/* Thumbnails row */}
              {images.length > 1 && (
                <div className="flex gap-2 overflow-x-auto pb-1">
                  {images.map((imgUrl, idx) => (
                    <button
                      key={idx}
                      onClick={() => setSelectedImage(imgUrl)}
                      className={`w-14 h-14 rounded-xl bg-slate-950 border overflow-hidden shrink-0 transition-all ${
                        activeImg === imgUrl
                          ? "border-blue-500 ring-2 ring-blue-500/30"
                          : "border-slate-800 opacity-60 hover:opacity-100"
                      }`}
                    >
                      <img
                        src={imgUrl}
                        alt={`Thumbnail ${idx}`}
                        className="w-full h-full object-cover"
                      />
                    </button>
                  ))}
                </div>
              )}
            </div>

            {/* Product Meta & Details */}
            <div className="space-y-4">
              <div>
                <span className={`text-[11px] font-bold uppercase px-2.5 py-0.5 rounded-md border ${catBadge.bg} ${catBadge.text} ${catBadge.border}`}>
                  {product.category || "General"}
                </span>
                <h3 className="text-xl font-extrabold text-white mt-2">
                  {product.name}
                </h3>
                <p className="text-2xl font-bold text-mint-500 mt-1 font-mono tracking-tight">
                  {formatCurrency(product.price)}
                </p>
              </div>

              {/* Stock info */}
              <div className="grid grid-cols-2 gap-2 p-3 rounded-2xl bg-slate-900/60 border border-slate-800/80 text-xs">
                <div>
                  <span className="text-slate-400 block font-medium">Available Inventory</span>
                  <span className="text-white font-bold text-sm font-mono mt-0.5 block">
                    {product.quantity ?? product.qty ?? 1} Units
                  </span>
                </div>
                <div>
                  <span className="text-slate-400 block font-medium">Stock Status</span>
                  <span
                    className={`inline-block mt-0.5 font-bold ${
                      product.stockStatus === "out_of_stock"
                        ? "text-rose-400"
                        : product.stockStatus === "low"
                        ? "text-amber-400"
                        : "text-mint-500"
                    }`}
                  >
                    {product.stockStatus === "out_of_stock"
                      ? "Out of Stock"
                      : product.stockStatus === "low"
                      ? "Low Stock"
                      : "In Stock"}
                  </span>
                </div>
              </div>

              {/* Description */}
              <div>
                <h4 className="text-xs font-bold uppercase tracking-wider text-slate-400 mb-1">
                  Description
                </h4>
                <div className="p-3.5 rounded-2xl bg-slate-900/40 border border-slate-800/60 text-xs text-slate-300 leading-relaxed max-h-32 overflow-y-auto">
                  {product.description || "No description provided by the seller."}
                </div>
              </div>

              {/* Seller Reference */}
              <div className="p-3.5 rounded-2xl bg-blue-950/20 border border-blue-900/40 flex items-center justify-between">
                <div className="flex items-center gap-2.5">
                  <Store className="w-4 h-4 text-blue-400" />
                  <div>
                    <span className="text-[11px] text-slate-400 block font-medium">Uploaded By Seller</span>
                    <span className="text-xs font-bold text-blue-300 font-mono">
                      {product.shopId || "Unknown Shop"}
                    </span>
                  </div>
                </div>
                {product.shopId && (
                  <Link
                    href={`/sellers/${encodeURIComponent(product.shopId)}`}
                    onClick={onClose}
                    className="flex items-center gap-1 text-xs text-blue-400 hover:text-blue-300 font-bold underline"
                  >
                    <span>View Store</span>
                    <ExternalLink className="w-3 h-3" />
                  </Link>
                )}
              </div>

              {/* Timestamps */}
              <div className="text-[11px] text-slate-400 space-y-1 font-mono">
                <div>Listed: {formatDate(product.createdAt || "")}</div>
                {product.updatedAt && (
                  <div>Updated: {formatDate(product.updatedAt)}</div>
                )}
              </div>
            </div>
          </div>
        </div>

        {/* Footer Actions */}
        <div className="px-6 py-3.5 border-t border-slate-800 bg-slate-900/80 flex items-center justify-between">
          <span className="text-xs text-slate-500 font-mono">
            ID: {product.id}
          </span>
          <div className="flex items-center gap-2.5">
            <button
              onClick={() => setShowConfirmDelete(true)}
              className="flex items-center gap-1.5 px-3.5 py-1.5 rounded-xl bg-rose-600/10 hover:bg-rose-600/20 border border-rose-500/30 text-xs font-bold text-rose-400 transition-colors cursor-pointer"
            >
              <Trash2 className="w-3.5 h-3.5" />
              <span>Remove Product</span>
            </button>
            <button
              onClick={onClose}
              className="px-4 py-1.5 rounded-xl bg-slate-800 hover:bg-slate-700 text-xs font-bold text-slate-200 transition-colors"
            >
              Close
            </button>
          </div>
        </div>
      </div>
    </div>
  );
}
