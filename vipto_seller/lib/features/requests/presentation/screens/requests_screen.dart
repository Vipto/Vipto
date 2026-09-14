import 'package:flutter/material.dart';
import 'package:vipto_seller/features/inquiries/presentation/screens/inquiries_screen.dart';

/// Legacy alias that forwards to the modernized [InquiriesScreen].
class RequestsScreen extends StatelessWidget {
  final String shopId;

  const RequestsScreen({super.key, required this.shopId});

  @override
  Widget build(BuildContext context) {
    return InquiriesScreen(shopId: shopId);
  }
}