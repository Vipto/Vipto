import { LucideIcon } from "lucide-react";
import { cn } from "@/lib/utils";

interface StatCardProps {
  title: string;
  value: string | number;
  subtitle?: string;
  icon: LucideIcon;
  trend?: string;
  trendPositive?: boolean;
  color?: "blue" | "indigo" | "emerald" | "amber" | "rose" | "purple";
}

const colorMap = {
  blue: {
    bg: "bg-blue-500/10",
    border: "border-blue-500/20",
    text: "text-blue-400",
    glow: "hover:border-blue-500/40 hover:shadow-blue-500/10",
  },
  indigo: {
    bg: "bg-[#1E3A8A]/30",
    border: "border-indigo-500/20",
    text: "text-indigo-400",
    glow: "hover:border-indigo-500/40 hover:shadow-indigo-500/10",
  },
  emerald: {
    bg: "bg-emerald-500/10",
    border: "border-emerald-500/20",
    text: "text-[#10B981]",
    glow: "hover:border-emerald-500/40 hover:shadow-emerald-500/10",
  },
  amber: {
    bg: "bg-amber-500/10",
    border: "border-amber-500/20",
    text: "text-amber-400",
    glow: "hover:border-amber-500/40 hover:shadow-amber-500/10",
  },
  rose: {
    bg: "bg-rose-500/10",
    border: "border-rose-500/20",
    text: "text-rose-400",
    glow: "hover:border-rose-500/40 hover:shadow-rose-500/10",
  },
  purple: {
    bg: "bg-purple-500/10",
    border: "border-purple-500/20",
    text: "text-purple-400",
    glow: "hover:border-purple-500/40 hover:shadow-purple-500/10",
  },
};

export function StatCard({
  title,
  value,
  subtitle,
  icon: Icon,
  trend,
  trendPositive = true,
  color = "blue",
}: StatCardProps) {
  const styles = colorMap[color];

  return (
    <div
      className={cn(
        "glass-panel p-5 rounded-2xl transition-all duration-200 hover:-translate-y-0.5 hover:shadow-xl bg-[#0F172A]/70 border border-slate-800",
        styles.glow
      )}
    >
      <div className="flex items-start justify-between">
        <div>
          <p className="text-xs font-semibold uppercase tracking-wider text-slate-400">
            {title}
          </p>
          <h3 className="text-2xl font-black font-mono text-white mt-1.5 tracking-tight">
            {value}
          </h3>
        </div>
        <div
          className={cn(
            "w-11 h-11 rounded-xl flex items-center justify-center border",
            styles.bg,
            styles.border,
            styles.text
          )}
        >
          <Icon className="w-5 h-5" />
        </div>
      </div>

      {(subtitle || trend) && (
        <div className="mt-3.5 pt-3 border-t border-slate-800/80 flex items-center justify-between text-xs">
          {subtitle && <span className="text-slate-400 font-medium">{subtitle}</span>}
          {trend && (
            <span
              className={cn(
                "px-2 py-0.5 rounded-full font-semibold text-[11px]",
                trendPositive
                  ? "bg-emerald-500/10 text-[#10B981] border border-emerald-500/20"
                  : "bg-rose-500/10 text-rose-400 border border-rose-500/20"
              )}
            >
              {trend}
            </span>
          )}
        </div>
      )}
    </div>
  );
}

