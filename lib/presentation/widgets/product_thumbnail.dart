import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';

/// Displays product thumbnail with cached remote image loading and fallback icon.
class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({
    super.key,
    required this.category,
    this.imageUrl,
    this.size = 48,
  });

  final String category;
  final String? imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: StockFlowTheme.primaryTeal.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        _iconForCategory(category),
        color: StockFlowTheme.primaryTeal,
        size: size * 0.5,
      ),
    );

    if (imageUrl == null || imageUrl!.trim().isEmpty) {
      return placeholder;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: CachedNetworkImage(
        imageUrl: imageUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (context, url) => placeholder,
        errorWidget: (context, url, error) => placeholder,
      ),
    );
  }

  IconData _iconForCategory(String category) {
    final lower = category.toLowerCase();
    if (lower.contains('beverage') || lower.contains('coffee')) {
      return Icons.local_cafe_outlined;
    }
    if (lower.contains('bakery')) {
      return Icons.bakery_dining_outlined;
    }
    if (lower.contains('dairy')) {
      return Icons.egg_alt_outlined;
    }
    if (lower.contains('packaging')) {
      return Icons.inventory_2_outlined;
    }
    if (lower.contains('equipment')) {
      return Icons.build_outlined;
    }
    return Icons.storefront_outlined;
  }
}
