import 'package:flutter/material.dart';

class AppColors {
  // Order status colors — matches STATUS_COLORS in models/Order.js
  static const Map<String, Color> statusColors = {
    'Order Placed': Color(0xFF9E9E9E),
    'Cutting': Color(0xFFFFC107),
    'In Stitching': Color(0xFF2196F3),
    'Final Touches': Color(0xFFFF9800),
    'Ready for Pickup': Color(0xFF4CAF50),
  };

  static Color statusColor(String status) =>
      statusColors[status] ?? Colors.grey;

  static const Color primary = Color(0xFF1976D2);
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color accent = Color(0xFFFFA726);
  static const Color errorRed = Color(0xFFD32F2F);
  static const Color successGreen = Color(0xFF388E3C);
  static const Color warningAmber = Color(0xFFF57C00);
  static const Color lowStockRed = Color(0xFFE53935);
  static const Color surface = Color(0xFFF5F5F5);
}
