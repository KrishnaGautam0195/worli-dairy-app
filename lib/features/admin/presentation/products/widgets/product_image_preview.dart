import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../models/admin_product_model.dart';

/// Local placeholder thumbnail preview for dairy products.
class ProductImagePreview extends StatelessWidget {
  const ProductImagePreview({
    super.key,
    required this.preset,
    this.size = 46,
    this.borderRadius = 12,
  });

  final AdminProductImagePreset preset;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: preset.tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: preset.tint.withValues(alpha: 0.25)),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            preset.icon,
            color: preset.tint,
            size: size * 0.5,
          ),
          Positioned(
            right: 4,
            bottom: 4,
            child: Container(
              width: size * 0.18,
              height: size * 0.18,
              decoration: BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 1.2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
