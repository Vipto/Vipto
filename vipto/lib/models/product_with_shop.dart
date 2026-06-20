import 'product_model.dart';
import 'shop_model.dart';

class ProductWithShop {
  final ProductModel product;
  final ShopModel shop;
  final double distanceKm;

  const ProductWithShop({
    required this.product,
    required this.shop,
    required this.distanceKm,
  });

  String get distanceLabel {
    if (distanceKm < 1) {
      return '${(distanceKm * 1000).toStringAsFixed(0)}m away';
    }
    return '${distanceKm.toStringAsFixed(1)} km away';
  }
}
