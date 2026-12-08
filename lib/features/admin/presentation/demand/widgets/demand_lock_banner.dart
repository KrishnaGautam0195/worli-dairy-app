import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../../models/admin_dashboard_models.dart';
import '../models/admin_demand_model.dart';
import 'demand_status_badge.dart';

/// Displays Draft vs Locked demand sheet state and local demo lock trigger.
class DemandLockBanner extends StatelessWidget {
  const DemandLockBanner({
    super.key,
    required this.sheet,
    required this.onRequestLockDemo,
  });

  final AdminDemandSheetSnapshot sheet;
  final VoidCallback onRequestLockDemo;

  @override
  Widget build(BuildContext context) {
    final isLocked = sheet.status == AdminDemandStatus.locked;
    final accentColor = isLocked ? AppColors.delivered : AppColors.pending;

    return Container(
      key: const Key('admin_demand_lock_banner'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.45)),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    isLocked
                        ? Icons.lock_clock_rounded
                        : Icons.schedule_rounded,
                    size: 20,
                    color: accentColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          DemandStatusBadge(status: sheet.status),
                          BaseText(
                            value: isLocked
                                ? 'Locked at ${sheet.lockTimestampIstLabel}'
                                : '8:00 PM IST Cutoff Reminder (Static UI Preview)',
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      BaseText(
                        value: isLocked
                            ? 'Procurement and packing sheet is locked (Local UI Demo). Editing and skip/adjustment controls are disabled for staff consistency.'
                            : sheet.cutoffReminderText,
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isLocked)
            OutlinedButton.icon(
              key: const Key('admin_demand_locked_disabled_button'),
              onPressed: null,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.lock_rounded, size: 16),
              label: BaseText(
                value: 'Sheet Locked (Demo)',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.disabled,
                ),
              ),
            )
          else
            AppButton(
              key: const Key('admin_demand_lock_demo_button'),
              text: 'Lock Sheet (Demo)',
              leadingIcon: const Icon(
                Icons.lock_outline_rounded,
                size: 17,
                color: AppColors.surface,
              ),
              onPressed: onRequestLockDemo,
              height: 42,
              borderRadius: 12,
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
        ],
      ),
    );
  }
}
