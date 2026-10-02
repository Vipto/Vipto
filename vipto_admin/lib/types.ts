export interface LocationCoords {
  lat: string;
  lng: string;
}

export interface User {
  id: string;
  name: string;
  phone: string;
  role: 'buyer' | 'seller' | string;
  createdAt: string;
  location?: LocationCoords;
  // Seller specific fields
  category?: string;
  address?: string;
  openHours?: string;
  memberSince?: string;
  isVerified?: string | boolean;
}

export interface Product {
  id: string;
  shopId: string;
  name: string;
  category: string;
  price: string;
  description: string;
  quantity?: number;
  qty?: number;
  inStock?: boolean;
  stockStatus?: 'in_stock' | 'low' | 'out_of_stock' | string;
  imageUrl: string;
  imageUrls?: string[];
  imageCount?: string | number;
  createdAt?: string;
  updatedAt?: string;
}

export interface RequestItem {
  id: string;
  productId: string;
  shopId: string;
  userId: string;
  status: 'pending' | 'confirmed' | 'rejected' | string;
  buyerPhone: string;
  createdAt: string;
  respondedAt?: string;
  productName: string;
  shopName: string;
  imageUrl: string;
}

export interface SellerWithStats extends User {
  productCount: number;
  pendingRequests: number;
  confirmedRequests: number;
  totalRequests: number;
  products?: Product[];
}

export interface DashboardMetrics {
  totalBuyers: number;
  totalSellers: number;
  verifiedSellers: number;
  totalProducts: number;
  totalRequests: number;
  pendingRequests: number;
  confirmedRequests: number;
  rejectedRequests: number;
  recentUsers: User[];
  recentProducts: Product[];
  recentRequests: RequestItem[];
}
