import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'models/admin_customers_store.dart';
import 'widgets/wallet_adjustment_dialog.dart';

/// Dedicated Admin screen for demo manual wallet Credit / Debit adjustments.
class AdminWalletAdjustmentScreen extends StatelessWidget {
  const AdminWalletAdjustmentScreen({
    super.key,
    required this.customerId,
    required this.store,
  });

  final String customerId;
  final AdminCustomersStore store;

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
              final isMobile = constraints.maxWidth < 640;

              return SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            label: BaseText(
                              value: 'Back to Wallet History',
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: EdgeInsets.all(isMobile ? 18 : 24),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: WalletAdjustmentFormBody(
                            customer: customer,
                            onCancel: () => Navigator.of(context).pop(),
                            onSubmitConfirmed: (submission) {
                              store.applyManualWalletAdjustment(
                                customerId: customer.id,
                                adjustmentType: submission.type,
                                amountInr: submission.amountInr,
                                reason: submission.reason,
                                referenceNote: submission.referenceNote,
                              );
                              Navigator.of(context).pop(submission);
                            },
                          ),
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
