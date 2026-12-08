import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_customer_model.dart';
import 'customer_status_badge.dart';

/// Displays a confirmation dialog before toggling a customer's status locally.
Future<bool> confirmCustomerStatusChangeDialog({
  required BuildContext context,
  required AdminCustomerModel customer,
}) async {
  final willActivate = customer.status != AdminCustomerStatus.active;
  final actionLabel = willActivate ? 'Activate' : 'Deactivate';

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: const Key('admin_customer_status_confirm_dialog'),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: BaseText(
        value: '$actionLabel Customer',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize18,
          color: AppColors.textPrimary,
        ),
      ),
      content: BaseText(
        value: willActivate
            ? 'Mark ${customer.name} (${customer.id}) as Active? This updates the local Admin UI status only.'
            : 'Mark ${customer.name} (${customer.id}) as Inactive? This updates the local Admin UI status only without blocking mobile login.',
        showTranslation: false,
        style: regularTextStyle(
          fontSize: fontSize13,
          color: AppColors.textSecondary,
          height: 1.45,
        ),
      ),
      actions: [
        TextButton(
          key: const Key('admin_customer_status_cancel_button'),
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
          key: const Key('admin_customer_status_confirm_button'),
          text: actionLabel,
          width: 124,
          height: 40,
          borderRadius: 12,
          backgroundColor: willActivate ? AppColors.primary : AppColors.error,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
    ),
  );

  return confirmed == true;
}

/// Shows a clean modal dialog listing all dummy subscriptions for a customer.
void showCustomerSubscriptionsDialog({
  required BuildContext context,
  required AdminCustomerModel customer,
}) {
  showDialog<void>(
    context: context,
    builder: (dialogContext) => Dialog(
      key: const Key('admin_customer_subscriptions_dialog'),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BaseText(
                          value: '${customer.name} — Subscriptions',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        BaseText(
                          value:
                              '${customer.id} • Read-only dummy subscription records',
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 14),
              Flexible(
                child: customer.subscriptions.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: BaseText(
                            value:
                                'No active or paused dummy subscriptions for this customer.',
                            showTranslation: false,
                            textAlign: TextAlign.center,
                            style: regularTextStyle(
                              fontSize: fontSize13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        itemCount: customer.subscriptions.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          return _SubscriptionRecordTile(
                            item: customer.subscriptions[index],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Section A: Customer Information card.
class CustomerInfoSection extends StatelessWidget {
  const CustomerInfoSection({
    super.key,
    required this.customer,
    required this.onToggleStatus,
  });

  final AdminCustomerModel customer;
  final VoidCallback onToggleStatus;

  @override
  Widget build(BuildContext context) {
    final isActive = customer.status == AdminCustomerStatus.active;

    return _SectionCard(
      title: 'Customer Information',
      subtitle: 'Profile, delivery hub area, and account status',
      trailing: OutlinedButton.icon(
        key: const Key('admin_customer_details_status_toggle'),
        onPressed: onToggleStatus,
        style: OutlinedButton.styleFrom(
          foregroundColor: isActive ? AppColors.error : AppColors.primary,
          side: BorderSide(
            color: isActive ? AppColors.error : AppColors.primary,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
        icon: Icon(
          isActive
              ? Icons.pause_circle_outline_rounded
              : Icons.check_circle_outline_rounded,
          size: 18,
        ),
        label: BaseText(
          value: isActive ? 'Deactivate Customer' : 'Activate Customer',
          showTranslation: false,
          style: semiBoldTextStyle(
            fontSize: fontSize12,
            color: isActive ? AppColors.error : AppColors.primary,
          ),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTwoCol = constraints.maxWidth >= 600;
          final items = [
            _InfoField(label: 'Customer ID', value: customer.id),
            _InfoField(label: 'Full Name', value: customer.name),
            _InfoField(label: 'Phone Number', value: customer.maskedPhone),
            _InfoField(
              label: 'Email',
              value: customer.email ?? 'Not provided (Dummy profile)',
            ),
            _InfoField(label: 'Area', value: customer.area),
            _InfoField(label: 'Joined Date', value: customer.joinedDate),
            _InfoField(
              label: 'Delivery Address',
              value: customer.address,
              spanFull: true,
            ),
          ];

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  CustomerStatusBadge(status: customer.status),
                  BaseText(
                    value: isActive
                        ? 'Eligible for scheduled dairy deliveries (Static UI)'
                        : 'Inactive customer profile (Static UI)',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 14,
                runSpacing: 12,
                children: items.map((field) {
                  final width = (!isTwoCol || field.spanFull)
                      ? constraints.maxWidth
                      : (constraints.maxWidth - 14) / 2;
                  return SizedBox(
                    width: width,
                    child: Container(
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
                            value: field.label,
                            showTranslation: false,
                            style: regularTextStyle(
                              fontSize: fontSize11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          BaseText(
                            value: field.value,
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Section B: Subscription Overview card.
class CustomerSubscriptionsOverviewSection extends StatelessWidget {
  const CustomerSubscriptionsOverviewSection({
    super.key,
    required this.customer,
    required this.onViewAllSubscriptions,
  });

  final AdminCustomerModel customer;
  final VoidCallback onViewAllSubscriptions;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Subscription Overview',
      subtitle: 'Read-only dummy recurring dairy subscriptions',
      trailing: TextButton.icon(
        key: const Key('admin_customer_view_all_subs_button'),
        onPressed: onViewAllSubscriptions,
        icon: const Icon(
          Icons.open_in_new_rounded,
          size: 16,
          color: AppColors.primary,
        ),
        label: BaseText(
          value: 'View All Subscriptions',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize12,
            color: AppColors.primary,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              _MiniMetricPill(
                label: 'Active Subscriptions',
                value: '${customer.activeSubscriptionCount}',
                color: AppColors.delivered,
              ),
              _MiniMetricPill(
                label: 'Paused Subscriptions',
                value: '${customer.pausedSubscriptionCount}',
                color: AppColors.warning,
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (customer.subscriptions.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: BaseText(
                value:
                    'This customer does not have any active or paused dummy subscriptions.',
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            Column(
              children: customer.subscriptions
                  .map(
                    (sub) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _SubscriptionRecordTile(item: sub),
                    ),
                  )
                  .toList(),
            ),
        ],
      ),
    );
  }
}

/// Section C: Wallet Overview card.
class CustomerWalletOverviewSection extends StatelessWidget {
  const CustomerWalletOverviewSection({
    super.key,
    required this.customer,
    required this.onViewWalletHistory,
    required this.onManualAdjustment,
  });

  final AdminCustomerModel customer;
  final VoidCallback onViewWalletHistory;
  final VoidCallback onManualAdjustment;

  @override
  Widget build(BuildContext context) {
    final recentTx = customer.walletTransactions.take(3).toList();

    return _SectionCard(
      title: 'Wallet Overview',
      subtitle: 'Dummy balance summary and latest transactions',
      trailing: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            key: const Key('admin_customer_manual_adjust_button'),
            onPressed: onManualAdjustment,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            icon: const Icon(Icons.tune_rounded, size: 16),
            label: BaseText(
              value: 'Manual Adjust (Demo)',
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: AppColors.primary,
              ),
            ),
          ),
          TextButton.icon(
            key: const Key('admin_customer_view_wallet_history_button'),
            onPressed: onViewWalletHistory,
            icon: const Icon(
              Icons.receipt_long_outlined,
              size: 16,
              color: AppColors.primary,
            ),
            label: BaseText(
              value: 'View Wallet History',
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize12,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              _MiniMetricPill(
                label: 'Current Dummy Balance',
                value: customer.formattedBalance,
                color: customer.walletBalanceInr < 100
                    ? AppColors.error
                    : AppColors.primary,
              ),
              _MiniMetricPill(
                label: 'Total Dummy Credits',
                value: formatAdminInr(customer.totalDummyCredits),
                color: AppColors.delivered,
              ),
              _MiniMetricPill(
                label: 'Total Dummy Debits',
                value: formatAdminInr(customer.totalDummyDebits),
                color: AppColors.error,
              ),
            ],
          ),
          const SizedBox(height: 14),
          BaseText(
            value: 'Recent Transactions',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          if (recentTx.isEmpty)
            BaseText(
              value: 'No dummy wallet transactions recorded.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.textSecondary,
              ),
            )
          else
            Column(
              children: recentTx.map((tx) {
                final sign = tx.type.isCredit ? '+' : '-';
                final color =
                    tx.type.isCredit ? AppColors.delivered : AppColors.error;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BaseText(
                              value: tx.type.label,
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize12,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            BaseText(
                              value: tx.description,
                              showTranslation: false,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: regularTextStyle(
                                fontSize: fontSize12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            BaseText(
                              value: tx.dateLabel,
                              showTranslation: false,
                              style: regularTextStyle(
                                fontSize: fontSize11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          BaseText(
                            value: '$sign${formatAdminInr(tx.amountInr)}',
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize13,
                              color: color,
                            ),
                          ),
                          const SizedBox(height: 2),
                          BaseText(
                            value:
                                'Bal: ${formatAdminInr(tx.resultingBalanceInr)}',
                            showTranslation: false,
                            style: regularTextStyle(
                              fontSize: fontSize11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

/// Section D: Sample static customer activity timeline.
class CustomerActivityTimelineSection extends StatelessWidget {
  const CustomerActivityTimelineSection({
    super.key,
    required this.activities,
  });

  final List<AdminCustomerActivityItem> activities;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: 'Customer Activity',
      subtitle: 'Sample static activity timeline (illustrative events)',
      child: Column(
        children: activities.asMap().entries.map((entry) {
          final index = entry.key;
          final activity = entry.value;
          final isLast = index == activities.length - 1;

          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: activity.accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    activity.icon,
                    size: 18,
                    color: activity.accentColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      border: isLast
                          ? null
                          : const Border(
                              bottom: BorderSide(color: AppColors.border),
                            ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: BaseText(
                                value: activity.title,
                                showTranslation: false,
                                style: boldTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            BaseText(
                              value: activity.timestamp,
                              showTranslation: false,
                              style: regularTextStyle(
                                fontSize: fontSize11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        BaseText(
                          value: activity.description,
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _SubscriptionRecordTile extends StatelessWidget {
  const _SubscriptionRecordTile({required this.item});

  final AdminCustomerSubscriptionItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BaseText(
                value: item.productName,
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize14,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              BaseText(
                value:
                    'Qty: ${item.quantity} × ${item.unit}  •  ${item.frequency}  •  Started ${item.startDate}',
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          SubscriptionStatusBadge(status: item.status),
        ],
      ),
    );
  }
}

class _MiniMetricPill extends StatelessWidget {
  const _MiniMetricPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          BaseText(
            value: label,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BaseText(
                    value: title,
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize17,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  BaseText(
                    value: subtitle,
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _InfoField {
  const _InfoField({
    required this.label,
    required this.value,
    this.spanFull = false,
  });

  final String label;
  final String value;
  final bool spanFull;
}
