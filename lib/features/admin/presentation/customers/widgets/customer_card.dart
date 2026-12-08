import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_customer_model.dart';
import 'customer_status_badge.dart';

/// Responsive customer summary card displayed on tablet and mobile viewports.
class CustomerCard extends StatelessWidget {
  const CustomerCard({
    super.key,
    required this.customer,
    required this.onViewDetails,
    required this.onViewSubscriptions,
    required this.onViewWallet,
    required this.onToggleStatus,
  });

  final AdminCustomerModel customer;
  final VoidCallback onViewDetails;
  final VoidCallback onViewSubscriptions;
  final VoidCallback onViewWallet;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) {
    final isActive = customer.status == AdminCustomerStatus.active;

    return InkWell(
      key: Key('admin_customer_card_${customer.id}'),
      onTap: onViewDetails,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 21,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: BaseText(
                    value: customer.name.isNotEmpty
                        ? customer.name[0].toUpperCase()
                        : 'C',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize15,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: BaseText(
                              value: customer.name,
                              showTranslation: false,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: boldTextStyle(
                                fontSize: fontSize15,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CustomerStatusBadge(status: customer.status),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          BaseText(
                            value: customer.id,
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.primary,
                            ),
                          ),
                          BaseText(
                            value: '• ${customer.maskedPhone}',
                            showTranslation: false,
                            style: regularTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BaseText(
                    value: '${customer.area} — ${customer.address}',
                    showTranslation: false,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      _infoChip(
                        'Wallet: ${customer.formattedBalance}',
                        valueColor: customer.walletBalanceInr < 100
                            ? AppColors.error
                            : AppColors.primary,
                      ),
                      _infoChip(
                        'Active Subs: ${customer.activeSubscriptionCount}',
                      ),
                      _infoChip('Joined: ${customer.joinedDate}'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: onViewDetails,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: BaseText(
                        value: 'View Details',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: onViewSubscriptions,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: BaseText(
                        value: 'Subscriptions',
                        showTranslation: false,
                        style: mediumTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: onViewWallet,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: BaseText(
                        value: 'Wallet',
                        showTranslation: false,
                        style: mediumTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                Switch.adaptive(
                  key: Key('admin_customer_card_toggle_${customer.id}'),
                  value: isActive,
                  activeThumbColor: AppColors.surface,
                  activeTrackColor: AppColors.primary,
                  onChanged: (_) => onToggleStatus(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoChip(String text, {Color valueColor = AppColors.textPrimary}) {
    return BaseText(
      value: text,
      showTranslation: false,
      style: semiBoldTextStyle(
        fontSize: fontSize12,
        color: valueColor,
      ),
    );
  }
}
