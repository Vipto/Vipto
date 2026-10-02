"use client";

import { Product } from "@/lib/types";
import { formatCurrency, getCategoryBadge } from "@/lib/utils";
import { Package, Image as ImageIcon } from "lucide-react";

interface ProductCardProps {
  product: Product;
  onClick: (product: Product) => void;
}

export function ProductCard({ product, onClick }: ProductCardProps) {
  const catBadge = getCategoryBadge(product.category);
  const images = product.imageUrls && product.imageUrls.length > 0
    ? product.imageUrls
    : product.imageUrl
    ? [product.imageUrl]
    : [];

  const mainImage = images[0];

  return (
    <div
      onClick={() => onClick(product)}
      className="glass-panel glass-panel-hover rounded-2xl overflow-hidden cursor-pointer flex flex-col group bg-[#0F172A]/70 border border-slate-800"
    >
      {/* Image Preview Container */}
      <div className="aspect-[4/3] w-full bg-slate-950 relative overflow-hidden flex items-center justify-center border-b border-slate-800/80">
        {mainImage ? (
          <img
            src={mainImage}
            alt={product.name}
            className="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300"
            loading="lazy"
          />
        ) : (
          <div className="flex flex-col items-center justify-center text-slate-600">
            <Package className="w-10 h-10 mb-1 opacity-50" />
            <span className="text-[11px]">No image</span>
          </div>
        )}

        {/* Category Badge */}
        <div className="absolute top-2.5 left-2.5">
          <span
            className={`text-[10px] font-bold uppercase px-2 py-0.5 rounded-md backdrop-blur-md border ${catBadge.bg} ${catBadge.text} ${catBadge.border}`}
          >
            {product.category || "General"}
          </span>
        </div>

        {/* Image count */}
        {images.length > 1 && (
          <div className="absolute bottom-2 right-2 px-1.5 py-0.5 rounded bg-black/70 backdrop-blur-md text-[10px] font-semibold text-white flex items-center gap-1 border border-white/10 font-mono">
            <ImageIcon className="w-3 h-3" />
            <span>{images.length}</span>
          </div>
        )}
      </div>

      {/* Product Details */}
      <div className="p-4 flex-1 flex flex-col justify-between space-y-3 font-sans">
        <div>
          <h4 className="font-bold text-white text-sm line-clamp-1 group-hover:text-blue-400 transition-colors">
            {product.name || "Untitled Product"}
          </h4>
          <p className="text-xs text-slate-400 mt-1 line-clamp-2">
            {product.description || "No description provided."}
          </p>
        </div>

        <div className="pt-2 border-t border-slate-800/60 flex items-center justify-between">
          <div>
            <span className="text-[10px] text-slate-400 uppercase font-semibold block">Price</span>
            <span className="text-sm font-black text-[#10B981] font-mono">
              {formatCurrency(product.price)}
            </span>
          </div>

          <div className="text-right">
            <span className="text-[10px] text-slate-400 uppercase font-semibold block">Stock</span>
            <span
              className={`text-xs font-bold font-mono ${
                product.stockStatus === "out_of_stock"
                  ? "text-rose-400"
                  : product.stockStatus === "low"
                  ? "text-amber-400"
                  : "text-slate-300"
              }`}
            >
              {product.quantity ?? product.qty ?? 1} units
            </span>
          </div>
        </div>
      </div>
    </div>
  );
}

