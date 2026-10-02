import { initializeApp, getApps, getApp } from "firebase/app";
import {
  getFirestore,
  collection,
  doc,
  getDocs,
  getDoc,
  updateDoc,
  deleteDoc,
  query,
  where,
  orderBy,
  limit,
  onSnapshot,
  Timestamp,
} from "firebase/firestore";
import { User, Product, RequestItem, SellerWithStats, DashboardMetrics } from "./types";

const firebaseConfig = {
  apiKey: process.env.NEXT_PUBLIC_FIREBASE_API_KEY || "AIzaSyAl0iARfdsosb3Mi4FsKb6WO7F4hpvY-nM",
  authDomain: process.env.NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN || "vipto-india.firebaseapp.com",
  projectId: process.env.NEXT_PUBLIC_FIREBASE_PROJECT_ID || "vipto-india",
  storageBucket: process.env.NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET || "vipto-india.firebasestorage.app",
  messagingSenderId: process.env.NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID || "878020037425",
  appId: process.env.NEXT_PUBLIC_FIREBASE_APP_ID || "1:878020037425:web:aa43600e88a6e5e700fe10",
};

// Initialize Firebase App
const app = getApps().length > 0 ? getApp() : initializeApp(firebaseConfig);
export const db = getFirestore(app);

// Helper to format Firestore timestamp/string
function formatTimestamp(val: any): string {
  if (!val) return new Date().toISOString();
  if (val instanceof Timestamp) {
    return val.toDate().toISOString();
  }
  if (typeof val === 'object' && val.seconds !== undefined) {
    return new Date(val.seconds * 1000).toISOString();
  }
  return String(val);
}

// Helper to format Firestore location object/string/number safely
function formatLocation(val: any): { lat: string; lng: string } {
  if (!val || typeof val !== 'object') return { lat: "0", lng: "0" };
  return {
    lat: String(val.lat ?? "0"),
    lng: String(val.lng ?? "0"),
  };
}

// ─── Fetch All Buyers ────────────────────────────────────────────────────────
export async function fetchBuyers(): Promise<User[]> {
  try {
    const q = query(collection(db, "users"), where("role", "==", "buyer"));
    const snap = await getDocs(q);
    return snap.docs.map((docSnap) => {
      const data = docSnap.data();
      return {
        id: docSnap.id,
        name: data.name || "Anonymous Buyer",
        phone: data.phone || docSnap.id,
        role: "buyer",
        createdAt: formatTimestamp(data.createdAt),
        location: formatLocation(data.location),
      };
    });

  } catch (error) {
    console.error("Error fetching buyers:", error);
    return [];
  }
}

// ─── Fetch All Sellers with Stats ───────────────────────────────────────────
export async function fetchSellers(): Promise<SellerWithStats[]> {
  try {
    const q = query(collection(db, "users"), where("role", "==", "seller"));
    const snap = await getDocs(q);

    // Also fetch all products & requests in batch to compute stats efficiently
    const [productsSnap, requestsSnap] = await Promise.all([
      getDocs(collection(db, "products")),
      getDocs(collection(db, "requests")),
    ]);

    const productsByShop: Record<string, Product[]> = {};
    productsSnap.docs.forEach((docSnap) => {
      const pData = docSnap.data();
      const shopId = pData.shopId || "";
      if (!productsByShop[shopId]) productsByShop[shopId] = [];
      productsByShop[shopId].push({
        id: docSnap.id,
        shopId: pData.shopId || "",
        name: pData.name || "Untitled Product",
        category: pData.category || "General",
        price: String(pData.price || "0"),
        description: pData.description || "",
        quantity: pData.quantity ?? pData.qty ?? 1,
        qty: pData.qty ?? pData.quantity ?? 1,
        inStock: pData.inStock ?? true,
        stockStatus: pData.stockStatus || "in_stock",
        imageUrl: pData.imageUrl || "",
        imageUrls: pData.imageUrls || (pData.imageUrl ? [pData.imageUrl] : []),
        imageCount: pData.imageCount || 1,
        createdAt: formatTimestamp(pData.createdAt),
        updatedAt: formatTimestamp(pData.updatedAt),
      });
    });

    const requestsByShop: Record<string, { pending: number; confirmed: number; total: number }> = {};
    requestsSnap.docs.forEach((docSnap) => {
      const rData = docSnap.data();
      const shopId = rData.shopId || "";
      if (!requestsByShop[shopId]) {
        requestsByShop[shopId] = { pending: 0, confirmed: 0, total: 0 };
      }
      requestsByShop[shopId].total += 1;
      if (rData.status === "pending") requestsByShop[shopId].pending += 1;
      if (rData.status === "confirmed") requestsByShop[shopId].confirmed += 1;
    });

    return snap.docs.map((docSnap) => {
      const data = docSnap.data();
      const shopId = docSnap.id;
      const cleanPhone = data.phone || shopId;
      const cleanKey = cleanPhone.replace(/^\+91/, '');
      const withPlusKey = cleanPhone.startsWith('+91') ? cleanPhone : `+91${cleanPhone}`;

      // Aggregate products matching either phone format
      const shopProducts = [
        ...(productsByShop[shopId] || []),
        ...(productsByShop[cleanKey] || []),
        ...(productsByShop[withPlusKey] || []),
      ].filter((v, i, a) => a.findIndex(t => t.id === v.id) === i);

      const rStats = requestsByShop[shopId] || requestsByShop[cleanKey] || requestsByShop[withPlusKey] || {
        pending: 0,
        confirmed: 0,
        total: 0,
      };

      const isVerified = data.isVerified === "true" || data.isVerified === true;

      return {
        id: shopId,
        name: data.name || data.shopName || "Unnamed Store",
        phone: cleanPhone,
        role: "seller",
        category: data.category || "General Store",
        address: data.address || "Address not provided",
        openHours: data.openHours || "10 AM - 8 PM",
        memberSince: data.memberSince || "2026",
        isVerified,
        createdAt: formatTimestamp(data.createdAt),
        location: formatLocation(data.location),
        productCount: shopProducts.length,
        pendingRequests: rStats.pending,
        confirmedRequests: rStats.confirmed,
        totalRequests: rStats.total,
        products: shopProducts,
      };
    });
  } catch (error) {
    console.error("Error fetching sellers:", error);
    return [];
  }
}

// ─── Fetch Specific Seller Details ───────────────────────────────────────────
export async function fetchSellerByPhone(rawInputPhone: string): Promise<SellerWithStats | null> {
  try {
    const cleanPhone = rawInputPhone.trim().replace(/\s+/g, '+');
    const withPlus = cleanPhone.startsWith('+') ? cleanPhone : `+${cleanPhone}`;
    const withoutPlus = cleanPhone.replace(/^\+/, '');
    const withoutCountryCode = cleanPhone.replace(/^\+?91/, '');

    // 1. Try direct doc ID lookups
    const candidateIds = [cleanPhone, withPlus, withoutPlus, withoutCountryCode, `+91${withoutCountryCode}`];
    let userDocSnap = null;

    for (const id of candidateIds) {
      if (!id) continue;
      const snap = await getDoc(doc(db, "users", id));
      if (snap.exists()) {
        userDocSnap = snap;
        break;
      }
    }

    // 2. If not found by doc ID, query by phone field
    if (!userDocSnap) {
      for (const ph of candidateIds) {
        if (!ph) continue;
        const q = query(collection(db, "users"), where("phone", "==", ph), limit(1));
        const qSnap = await getDocs(q);
        if (!qSnap.empty) {
          userDocSnap = qSnap.docs[0];
          break;
        }
      }
    }

    if (!userDocSnap || !userDocSnap.exists()) return null;

    const data = userDocSnap.data()!;
    const sellerId = userDocSnap.id;
    const shopIdCandidates = Array.from(new Set([sellerId, cleanPhone, withPlus, withoutCountryCode, data.phone].filter(Boolean)));

    // Fetch this seller's products
    const pSnap = await getDocs(
      query(collection(db, "products"), where("shopId", "in", shopIdCandidates))
    );

    const products: Product[] = pSnap.docs.map((d) => {
      const p = d.data();
      return {
        id: d.id,
        shopId: p.shopId || sellerId,
        name: p.name || "Untitled Product",
        category: p.category || "General",
        price: String(p.price || "0"),
        description: p.description || "",
        quantity: p.quantity ?? p.qty ?? 1,
        qty: p.qty ?? p.quantity ?? 1,
        inStock: p.inStock ?? true,
        stockStatus: p.stockStatus || "in_stock",
        imageUrl: p.imageUrl || "",
        imageUrls: p.imageUrls || (p.imageUrl ? [p.imageUrl] : []),
        imageCount: p.imageCount || 1,
        createdAt: formatTimestamp(p.createdAt),
        updatedAt: formatTimestamp(p.updatedAt),
      };
    });

    // Fetch this seller's requests
    const rSnap = await getDocs(
      query(collection(db, "requests"), where("shopId", "in", shopIdCandidates))
    );


    let pending = 0;
    let confirmed = 0;
    rSnap.docs.forEach((d) => {
      const st = d.data().status;
      if (st === "pending") pending++;
      if (st === "confirmed") confirmed++;
    });

    const isVerified = data.isVerified === "true" || data.isVerified === true;

    return {
      id: sellerId,
      name: data.name || data.shopName || "Unnamed Store",
      phone: data.phone || sellerId,
      role: "seller",
      category: data.category || "General Store",
      address: data.address || "Address not provided",
      openHours: data.openHours || "10 AM - 8 PM",
      memberSince: data.memberSince || "2026",
      isVerified,
      createdAt: formatTimestamp(data.createdAt),
      location: formatLocation(data.location),
      productCount: products.length,
      pendingRequests: pending,
      confirmedRequests: confirmed,
      totalRequests: rSnap.docs.length,
      products,
    };

  } catch (error) {
    console.error("Error fetching seller by phone:", error);
    return null;
  }
}

// ─── Fetch All Products ─────────────────────────────────────────────────────
export async function fetchAllProducts(): Promise<Product[]> {
  try {
    const snap = await getDocs(collection(db, "products"));
    return snap.docs.map((d) => {
      const p = d.data();
      return {
        id: d.id,
        shopId: p.shopId || "",
        name: p.name || "Untitled Product",
        category: p.category || "General",
        price: String(p.price || "0"),
        description: p.description || "",
        quantity: p.quantity ?? p.qty ?? 1,
        qty: p.qty ?? p.quantity ?? 1,
        inStock: p.inStock ?? true,
        stockStatus: p.stockStatus || "in_stock",
        imageUrl: p.imageUrl || "",
        imageUrls: p.imageUrls || (p.imageUrl ? [p.imageUrl] : []),
        imageCount: p.imageCount || 1,
        createdAt: formatTimestamp(p.createdAt),
        updatedAt: formatTimestamp(p.updatedAt),
      };
    });
  } catch (error) {
    console.error("Error fetching all products:", error);
    return [];
  }
}

// ─── Fetch All Requests ─────────────────────────────────────────────────────
export async function fetchAllRequests(): Promise<RequestItem[]> {
  try {
    const snap = await getDocs(collection(db, "requests"));
    return snap.docs.map((d) => {
      const r = d.data();
      return {
        id: d.id,
        productId: r.productId || "",
        shopId: r.shopId || "",
        userId: r.userId || "",
        status: r.status || "pending",
        buyerPhone: r.buyerPhone || "",
        createdAt: formatTimestamp(r.createdAt),
        respondedAt: r.respondedAt ? formatTimestamp(r.respondedAt) : undefined,
        productName: r.productName || "Product",
        shopName: r.shopName || "Store",
        imageUrl: r.imageUrl || "",
      };
    });
  } catch (error) {
    console.error("Error fetching requests:", error);
    return [];
  }
}

// ─── Toggle Seller Verification ─────────────────────────────────────────────
export async function toggleSellerVerification(sellerId: string, isVerified: boolean): Promise<boolean> {
  try {
    const userRef = doc(db, "users", sellerId);
    await updateDoc(userRef, {
      isVerified: isVerified ? "true" : "false",
    });
    return true;
  } catch (error) {
    console.error("Error toggling verification:", error);
    return false;
  }
}

// ─── Delete Product ─────────────────────────────────────────────────────────
export async function deleteProduct(productId: string): Promise<boolean> {
  try {
    await deleteDoc(doc(db, "products", productId));
    return true;
  } catch (error) {
    console.error("Error deleting product:", error);
    return false;
  }
}

// ─── Update Product ─────────────────────────────────────────────────────────
export async function updateProduct(productId: string, data: Partial<Product>): Promise<boolean> {
  try {
    await updateDoc(doc(db, "products", productId), {
      ...data,
      updatedAt: new Date().toISOString(),
    });
    return true;
  } catch (error) {
    console.error("Error updating product:", error);
    return false;
  }
}
