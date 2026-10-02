"use client";

import { User, RequestItem } from "@/lib/types";
import {
  X,
  User as UserIcon,
  Phone,
  Calendar,
  MapPin,
  ExternalLink,
  ShoppingBag,
  CheckCircle2,
  Clock,
  XCircle,
} from "lucide-react";
import { formatDate } from "@/lib/utils";

interface UserDetailModalProps {
  user: User | null;
  userRequests: RequestItem[];
  onClose: () => void;
}

export function UserDetailModal({
  user,
  userRequests,
  onClose,
}: UserDetailModalProps) {
  if (!user) return null;

  const lat = String(user.location?.lat ?? "0");
  const lng = String(user.location?.lng ?? "0");
  const hasLocation = lat !== "0" && lng !== "0" && lat !== "" && lng !== "" && lat !== "undefined" && lng !== "undefined";
  const googleMapsUrl = `https://www.google.com/maps/search/?api=1&query=${lat},${lng}`;


  const confirmedCount = userRequests.filter((r) => r.status === "confirmed").length;
  const pendingCount = userRequests.filter((r) => r.status === "pending").length;

  return (
    <div className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/80 backdrop-blur-sm animate-fade-in font-sans">
      <div
        className="glass-panel w-full max-w-2xl rounded-2xl overflow-hidden shadow-2xl border border-slate-700/60 max-h-[90vh] flex flex-col bg-[#0F172A]"
        onClick={(e) => e.stopPropagation()}
      >
        {/* Header */}
        <div className="px-6 py-4 border-b border-slate-800 flex items-center justify-between bg-slate-900/80">
          <div className="flex items-center gap-3">
            <div className="w-9 h-9 rounded-xl bg-blue-500/10 border border-blue-500/20 flex items-center justify-center text-blue-400">
              <UserIcon className="w-5 h-5" />
            </div>
            <div>
              <h2 className="text-base font-bold text-white">
                {user.name || "Customer Profile"}
              </h2>
              <p className="text-xs text-slate-400 font-mono">ID: {user.id}</p>
            </div>
          </div>
          <button
            onClick={onClose}
            className="p-1.5 rounded-lg hover:bg-slate-800 text-slate-400 hover:text-white transition-colors cursor-pointer"
          >
            <X className="w-5 h-5" />
          </button>
        </div>

        {/* Body */}
        <div className="p-6 overflow-y-auto space-y-6">
          {/* Quick Info Grid */}
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
            <div className="p-3.5 rounded-xl bg-slate-900/50 border border-slate-800 flex items-center gap-3">
              <Phone className="w-4 h-4 text-emerald-400 shrink-0" />
              <div>
                <span className="text-[11px] text-slate-400 block font-medium">Contact Phone</span>
                <span className="text-xs font-bold text-white font-mono">{user.phone || "N/A"}</span>
              </div>
            </div>

            <div className="p-3.5 rounded-xl bg-slate-900/50 border border-slate-800 flex items-center gap-3">
              <Calendar className="w-4 h-4 text-blue-400 shrink-0" />
              <div>
                <span className="text-[11px] text-slate-400 block font-medium">Joined On</span>
                <span className="text-xs font-bold text-white font-mono">{formatDate(user.createdAt)}</span>
              </div>
            </div>
          </div>

          {/* Location Details */}
          <div className="p-4 rounded-xl bg-slate-900/40 border border-slate-800 space-y-2">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2 text-xs font-semibold text-slate-300">
                <MapPin className="w-4 h-4 text-rose-400" />
                <span>Geographic Location</span>
              </div>
              {hasLocation && (
                <a
                  href={googleMapsUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="flex items-center gap-1 text-xs text-blue-400 hover:text-blue-300 font-semibold"
                >
                  <span>Open in Google Maps</span>
                  <ExternalLink className="w-3 h-3" />
                </a>
              )}
            </div>
            <div className="text-xs text-slate-400 font-mono">
              Latitude: <span className="text-slate-200">{lat}</span> | Longitude: <span className="text-slate-200">{lng}</span>
            </div>
          </div>

          {/* Request History */}
          <div className="space-y-3">
            <div className="flex items-center justify-between">
              <h3 className="text-xs font-bold uppercase tracking-wider text-slate-300 flex items-center gap-2">
                <ShoppingBag className="w-4 h-4 text-amber-400" />
                <span>Order Inquiries History ({userRequests.length})</span>
              </h3>
              <div className="flex gap-2 text-[11px] font-mono">
                <span className="text-[#10B981] font-semibold">{confirmedCount} Confirmed</span>
                <span className="text-slate-600">•</span>
                <span className="text-amber-400 font-semibold">{pendingCount} Pending</span>
              </div>
            </div>

            {userRequests.length === 0 ? (
              <div className="p-6 rounded-xl bg-slate-900/30 border border-slate-800/80 text-center text-xs text-slate-500">
                No inquiries submitted yet by this buyer.
              </div>
            ) : (
              <div className="space-y-2 max-h-48 overflow-y-auto">
                {userRequests.map((req) => (
                  <div
                    key={req.id}
                    className="p-3 rounded-xl bg-slate-900/60 border border-slate-800/80 flex items-center justify-between gap-3 text-xs"
                  >
                    <div className="flex items-center gap-3">
                      {req.imageUrl ? (
                        <img
                          src={req.imageUrl}
                          alt={req.productName}
                          className="w-10 h-10 rounded-lg object-cover bg-slate-950 shrink-0"
                        />
                      ) : (
                        <div className="w-10 h-10 rounded-lg bg-slate-800 flex items-center justify-center shrink-0">
                          <ShoppingBag className="w-4 h-4 text-slate-500" />
                        </div>
                      )}
                      <div>
                        <span className="font-bold text-white block">{req.productName}</span>
                        <span className="text-slate-400 text-[11px] font-mono">Store: {req.shopName || req.shopId}</span>
                      </div>
                    </div>

                    <div className="text-right">
                      <span
                        className={`inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[10px] font-semibold uppercase font-mono ${
                          req.status === "confirmed"
                            ? "bg-emerald-500/10 text-[#10B981] border border-emerald-500/20"
                            : req.status === "rejected"
                            ? "bg-rose-500/10 text-rose-400 border border-rose-500/20"
                            : "bg-amber-500/10 text-amber-400 border border-amber-500/20"
                        }`}
                      >
                        {req.status}
                      </span>
                      <span className="text-[10px] text-slate-500 block mt-1 font-mono">
                        {formatDate(req.createdAt)}
                      </span>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>

        {/* Footer */}
        <div className="px-6 py-3 border-t border-slate-800 bg-slate-900/80 flex justify-end">
          <button
            onClick={onClose}
            className="px-4 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 text-xs font-semibold text-slate-200 transition-colors cursor-pointer"
          >
            Close
          </button>
        </div>
      </div>
    </div>
  );
}

