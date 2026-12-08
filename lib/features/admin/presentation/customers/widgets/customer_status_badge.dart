import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_customer_model.dart';

/// Displays Active or Inactive status badge for a customer record.
class CustomerStatusBadge extends StatelessWidget {
  const CustomerStatusBadge({
    super.key,
    required this.status,
  });

  final AdminCustomerStatus status;

  @override
  Widget build(BuildContext context) {
    final isActive = status == AdminCustomerStatus.active;
    return _StatusPill(
      label: status.label,
      color: isActive ? AppColors.delivered : AppColors.error,
    );
  }
}

/// Displays Active or Paused status badge for a dummy customer subscription.
class SubscriptionStatusBadge extends StatelessWidget {
  const SubscriptionStatusBadge({
    super.key,
    required this.status,
  });

  final AdminCustomerSubscriptionStatus status;

  @override
  Widget build(BuildContext context) {
    final isActive = status == AdminCustomerSubscriptionStatus.active;
    return _StatusPill(
      label: status.label,
      color: isActive ? AppColors.delivered : AppColors.warning,
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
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
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          BaseText(
            value: label,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize11,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
