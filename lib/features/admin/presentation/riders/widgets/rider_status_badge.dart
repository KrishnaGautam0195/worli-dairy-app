import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';

/// Shared pill badge for Active/Inactive and Assigned/Unassigned states.
class RiderRouteStatusPill extends StatelessWidget {
  const RiderRouteStatusPill({
    super.key,
    required this.label,
    required this.isPositive,
  });

  final String label;
  final bool isPositive;

  @override
  Widget build(BuildContext context) {
    final color = isPositive ? AppColors.delivered : AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          BaseText(
            value: label,
            showTranslation: false,
            style: boldTextStyle(fontSize: fontSize11, color: color),
          ),
        ],
      ),
    );
  }
}

/// Shared confirmation dialog for Activating / Deactivating a Rider or Route.
Future<bool> confirmStatusChangeDialog({
  required BuildContext context,
  required String entityLabel,
  required String name,
  required bool currentlyActive,
}) async {
  final actionLabel = currentlyActive ? 'Deactivate' : 'Activate';

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const Key('admin_rider_route_status_confirm_dialog'),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: BaseText(
        value: '$actionLabel $entityLabel',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize18,
          color: AppColors.textPrimary,
        ),
      ),
      content: BaseText(
        value: currentlyActive
            ? 'Mark $entityLabel "$name" as Inactive? New customer or route assignments cannot target inactive items.'
            : 'Mark $entityLabel "$name" as Active in local Admin state?',
        showTranslation: false,
        style: regularTextStyle(
          fontSize: fontSize13,
          color: AppColors.textSecondary,
          height: 1.45,
        ),
      ),
      actions: [
        TextButton(
          key: const Key('admin_rider_status_cancel_button'),
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: BaseText(
            value: 'Cancel',
            showTranslation: false,
            style: mediumTextStyle(
              fontSize: fontSize13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        AppButton(
          key: const Key('admin_rider_status_confirm_button'),
          text: actionLabel,
          width: 124,
          height: 40,
          borderRadius: 12,
          backgroundColor: currentlyActive
              ? AppColors.error
              : AppColors.primary,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    ),
  );

  return confirmed == true;
}
