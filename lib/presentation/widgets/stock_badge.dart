import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../models/product.dart';

/// Visual pill displaying current stock status (`In Stock`, `Low Stock`, `Out of Stock`).
class StockBadge extends StatelessWidget {
  const StockBadge({
    super.key,
    required this.status,
    this.quantity,
  });

  final StockStatus status;
  final int? quantity;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      StockStatus.inStock => ('In Stock', StockFlowTheme.successGreen),
      StockStatus.lowStock => ('Low Stock', StockFlowTheme.accentAmber),
      StockStatus.outOfStock => ('Out of Stock', StockFlowTheme.dangerRed),
    };

    final text = quantity != null ? '$label ($quantity)' : label;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
