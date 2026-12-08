import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_offer_model.dart';

/// Displays Active, Scheduled, Disabled, or Expired pill badge for an offer.
class OfferStatusBadge extends StatelessWidget {
  const OfferStatusBadge({
    super.key,
    required this.status,
  });

  final AdminOfferStatus status;

  @override
  Widget build(BuildContext context) {
    final color = status.color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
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
            value: status.label,
            showTranslation: false,
            style: boldTextStyle(fontSize: fontSize11, color: color),
          ),
        ],
      ),
    );
  }
}

/// Confirmation dialog shown before enabling or disabling an offer in demo state.
Future<bool> confirmOfferStatusDialog({
  required BuildContext context,
  required AdminOfferModel offer,
}) async {
  final willEnable = offer.status != AdminOfferStatus.active;
  final actionLabel = willEnable ? 'Enable' : 'Disable';

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const Key('admin_offer_status_confirm_dialog'),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: BaseText(
        value: '$actionLabel Offer (Demo)',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize18,
          color: AppColors.textPrimary,
        ),
      ),
      content: BaseText(
        value: willEnable
            ? 'Mark offer "${offer.name}" as Active in local Admin UI state? (Does not sync to Consumer app.)'
            : 'Disable offer "${offer.name}" in local Admin UI state?',
        showTranslation: false,
        style: regularTextStyle(
          fontSize: fontSize13,
          color: AppColors.textSecondary,
          height: 1.45,
        ),
      ),
      actions: [
        TextButton(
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
          key: const Key('admin_offer_status_confirm_button'),
          text: '$actionLabel Offer',
          width: 132,
          height: 40,
          borderRadius: 12,
          backgroundColor: willEnable ? AppColors.primary : AppColors.error,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    ),
  );

  return confirmed == true;
}
