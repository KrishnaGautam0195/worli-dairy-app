import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'admin_customer_wallet_screen.dart';
import 'admin_wallet_adjustment_screen.dart';
import 'models/admin_customer_model.dart';
import 'models/admin_customers_store.dart';
import 'widgets/customer_details_sections.dart';
import 'widgets/wallet_adjustment_dialog.dart';

/// Dedicated Admin Customer Details screen showing Info, Subscriptions, Wallet, and Activity.
class AdminCustomerDetailsScreen extends StatelessWidget {
  const AdminCustomerDetailsScreen({
    super.key,
    required this.customerId,
    required this.store,
  });

  final String customerId;
  final AdminCustomersStore store;

  Future<void> _handleToggleStatus(
    BuildContext context,
    AdminCustomerModel customer,
  ) async {
    final confirmed = await confirmCustomerStatusChangeDialog(
      context: context,
      customer: customer,
    );
    if (!context.mounted || !confirmed) return;

    final updated = store.toggleCustomerStatus(customer.id);
    if (updated == null) return;

    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${updated.name} marked as ${updated.status.label}.',
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _openWalletHistory(BuildContext context, AdminCustomerModel customer) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AdminCustomerWalletScreen(
          customerId: customer.id,
          store: store,
        ),
      ),
    );
  }

  Future<void> _openManualAdjustment(
    BuildContext context,
    AdminCustomerModel customer,
  ) async {
    final submission = await Navigator.of(context).push<WalletAdjustmentSubmission>(
      MaterialPageRoute<WalletAdjustmentSubmission>(
        builder: (_) => AdminWalletAdjustmentScreen(
          customerId: customer.id,
          store: store,
        ),
      ),
    );

    if (!context.mounted || submission == null) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'Demo ${submission.type.label} of ${formatAdminInr(submission.amountInr)} applied to ${customer.name}.',
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      activeSection: AdminNavSection.customers,
      onSelectSection: (section) {
        if (section == AdminNavSection.customers) {
          Navigator.of(context).pop();
          return;
        }
        Get.toNamed(section.route);
      },
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final customer = store.findById(customerId);
          if (customer == null) {
            return Center(
              child: BaseText(
                value: 'Customer record not found.',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize15,
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 980;
              final isMobile = constraints.maxWidth < 640;

              return SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1320),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            TextButton.icon(
                              key: const Key('admin_customer_details_back'),
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(
                                Icons.arrow_back_rounded,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              label: BaseText(
                                value: 'Back to Customer Directory',
                                showTranslation: false,
                                style: semiBoldTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            BaseText(
                              value: '${customer.id} • Joined ${customer.joinedDate}',
                              showTranslation: false,
                              style: mediumTextStyle(
                                fontSize: fontSize12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        CustomerInfoSection(
                          customer: customer,
                          onToggleStatus: () =>
                              _handleToggleStatus(context, customer),
                        ),
                        const SizedBox(height: 16),
                        if (isDesktop)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: CustomerSubscriptionsOverviewSection(
                                  customer: customer,
                                  onViewAllSubscriptions: () =>
                                      showCustomerSubscriptionsDialog(
                                        context: context,
                                        customer: customer,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: CustomerWalletOverviewSection(
                                  customer: customer,
                                  onViewWalletHistory: () =>
                                      _openWalletHistory(context, customer),
                                  onManualAdjustment: () =>
                                      _openManualAdjustment(context, customer),
                                ),
                              ),
                            ],
                          )
                        else ...[
                          CustomerSubscriptionsOverviewSection(
                            customer: customer,
                            onViewAllSubscriptions: () =>
                                showCustomerSubscriptionsDialog(
                                  context: context,
                                  customer: customer,
                                ),
                          ),
                          const SizedBox(height: 16),
                          CustomerWalletOverviewSection(
                            customer: customer,
                            onViewWalletHistory: () =>
                                _openWalletHistory(context, customer),
                            onManualAdjustment: () =>
                                _openManualAdjustment(context, customer),
                          ),
                        ],
                        const SizedBox(height: 16),
                        CustomerActivityTimelineSection(
                          activities: customer.activities,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
