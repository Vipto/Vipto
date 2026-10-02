import type { Config } from "tailwindcss";

const config: Config = {
  content: [
    "./pages/**/*.{js,ts,jsx,tsx,mdx}",
    "./components/**/*.{js,ts,jsx,tsx,mdx}",
    "./app/**/*.{js,ts,jsx,tsx,mdx}",
  ],
  darkMode: "class",
  theme: {
    extend: {
      fontFamily: {
        sans: ["var(--font-sans)", "-apple-system", "BlinkMacSystemFont", "sans-serif"],
        mono: ["var(--font-mono)", "monospace"],
      },
      colors: {
        background: "var(--background)",
        foreground: "var(--foreground)",
        navy: {
          900: "#050A22",
          800: "#0B1440", // Brand Navy 800
          700: "#132057",
          600: "#1E3A8A", // Brand Royal Blue 600
        },
        electric: {
          DEFAULT: "#2563EB",
          500: "#2563EB",
          600: "#1D4ED8",
        },
        mint: {
          50: "#F0FDF8",
          100: "#D1FAE5",
          500: "#10B981", // Brand Success Green
          700: "#065F46",
        },
        vipto: {
          50: "#EEF4FF",
          100: "#D9E5FF",
          200: "#BCD0FF",
          300: "#8EB1FF",
          400: "#5987FF",
          500: "#2563EB",
          600: "#1E3A8A",
          700: "#162B66",
          800: "#0B1440",
          900: "#050A22",
        },
        canvas: "#F8FAFC",
      },
    },
  },
  plugins: [],
};
export default config;
