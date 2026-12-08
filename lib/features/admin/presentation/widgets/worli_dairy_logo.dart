import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../gen/assets.gen.dart';

/// Displays the official Worli Dairy logo asset with preserved aspect ratio.
class WorliDairyLogo extends StatelessWidget {
  const WorliDairyLogo({
    super.key,
    required this.size,
    this.borderRadius = 12,
    this.padding = 6,
    this.backgroundColor = AppColors.background,
    this.borderColor = AppColors.border,
    this.showBorder = true,
    this.boxShadow,
  });

  final double size;
  final double borderRadius;
  final double padding;
  final Color backgroundColor;
  final Color borderColor;
  final bool showBorder;
  final List<BoxShadow>? boxShadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: showBorder ? Border.all(color: borderColor) : null,
        boxShadow: boxShadow,
      ),
      child: Image.asset(
        Assets.images.worliDairyAppLogo.path,
        fit: BoxFit.contain,
        semanticLabel: 'Worli Dairy logo',
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.storefront_rounded,
            size: size * 0.54,
            color: AppColors.primary,
          );
        },
      ),
    );
  }
}
