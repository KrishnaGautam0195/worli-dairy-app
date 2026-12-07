import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../utils/font_sizes.dart';
import '../utils/text_styles.dart';
import 'base_text.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final VoidCallback? onDisabledPressed;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? disabledBackgroundColor;
  final Color? disabledTextColor;
  final Widget? trailingIcon;
  final Widget? leadingIcon;
  final double? width;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool isLoading;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.onDisabledPressed,
    this.backgroundColor,
    this.textColor,
    this.disabledBackgroundColor,
    this.disabledTextColor,
    this.trailingIcon,
    this.leadingIcon,
    this.width,
    this.height,
    this.borderRadius = 30,
    this.padding = const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isVisuallyDisabled = (onPressed == null && !isLoading);
    final effectiveTextColor = isVisuallyDisabled
        ? (disabledTextColor ?? AppColors.cardBackground)
        : (textColor ?? AppColors.cardBackground);

    final effectiveBgColor = isVisuallyDisabled
        ? (disabledBackgroundColor ?? AppColors.disabled)
        : (backgroundColor ?? AppColors.primary);

    return ElevatedButton(
      onPressed: isLoading
          ? () {}
          : (onPressed ?? onDisabledPressed),
      style: ElevatedButton.styleFrom(
        backgroundColor: effectiveBgColor,
        foregroundColor: effectiveTextColor,
        disabledBackgroundColor:
            disabledBackgroundColor ?? AppColors.disabled,
        disabledForegroundColor: disabledTextColor ?? AppColors.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        padding: padding,
        minimumSize: Size(width ?? 0, height ?? 44),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: isLoading ? 0.0 : 1.0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leadingIcon != null) ...[
                  leadingIcon!,
                  const SizedBox(width: 8),
                ],
                BaseText(
                  value: text,
                  style: regularTextStyle(
                    fontSize: fontSize14,
                    color: effectiveTextColor,
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 6),
                  trailingIcon!,
                ],
              ],
            ),
          ),
          if (isLoading)
            SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: effectiveTextColor,
              ),
            ),
        ],
      ),
    );
  }
}
