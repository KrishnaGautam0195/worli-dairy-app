import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'admin_wallet_adjustment_screen.dart';
import 'models/admin_customer_model.dart';
import 'models/admin_customers_store.dart';
import 'widgets/wallet_adjustment_dialog.dart';

/// Admin-specific Customer Wallet view displaying dummy balance and ledger history.
class AdminCustomerWalletScreen extends StatelessWidget {
  const AdminCustomerWalletScreen({
    super.key,
    required this.customerId,
    required this.store,
  });

  final String customerId;
  final AdminCustomersStore store;

  Future<void> _openAdjustmentScreen(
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

  Future<void> _openQuickAdjustmentDialog(
    BuildContext context,
    AdminCustomerModel customer,
  ) async {
    final submission = await showDialog<WalletAdjustmentSubmission>(
      context: context,
      builder: (_) => WalletAdjustmentDialog(customer: customer),
    );

    if (!context.mounted || submission == null) return;
    store.applyManualWalletAdjustment(
      customerId: customer.id,
      adjustmentType: submission.type,
      amountInr: submission.amountInr,
      reason: submission.reason,
      referenceNote: submission.referenceNote,
    );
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
                value: 'Customer wallet record not found.',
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
              final width = constraints.maxWidth;
              final isDesktop = width >= 920;
              final isMobile = width < 640;

              return SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildTopNav(context),
                        const SizedBox(height: 12),
                        _buildWalletSummaryHeader(
                          context: context,
                          customer: customer,
                          isMobile: isMobile,
                        ),
                        const SizedBox(height: 18),
                        _buildLedgerSection(
                          customer: customer,
                          isDesktop: isDesktop,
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

  Widget _buildTopNav(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        key: const Key('admin_wallet_back_button'),
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(
          Icons.arrow_back_rounded,
          size: 18,
          color: AppColors.primary,
        ),
        label: BaseText(
          value: 'Back',
          showTranslation: false,
          style: semiBoldTextStyle(
            fontSize: fontSize13,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }

  Widget _buildWalletSummaryHeader({
    required BuildContext context,
    required AdminCustomerModel customer,
    required bool isMobile,
  }) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BaseText(
                        value: 'Customer Wallet History',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: isMobile ? fontSize19 : fontSize22,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: BaseText(
                          value: 'DUMMY DATA',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize10,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  BaseText(
                    value: '${customer.name} • ${customer.id}',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    key: const Key('admin_wallet_quick_dialog_button'),
                    onPressed: () =>
                        _openQuickAdjustmentDialog(context, customer),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.bolt_rounded, size: 17),
                    label: BaseText(
                      value: 'Quick Adjust Dialog',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  AppButton(
                    key: const Key('admin_wallet_manual_adjustment_button'),
                    text: 'Manual Credit / Debit',
                    leadingIcon: const Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: AppColors.surface,
                    ),
                    onPressed: () => _openAdjustmentScreen(context, customer),
                    height: 44,
                    borderRadius: 12,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _summaryPill(
                label: 'Current Dummy Balance',
                value: customer.formattedBalance,
                color: customer.walletBalanceInr < 100
                    ? AppColors.error
                    : AppColors.primary,
              ),
              _summaryPill(
                label: 'Total Dummy Credits',
                value: formatAdminInr(customer.totalDummyCredits),
                color: AppColors.delivered,
              ),
              _summaryPill(
                label: 'Total Dummy Debits',
                value: formatAdminInr(customer.totalDummyDebits),
                color: AppColors.error,
              ),
              _summaryPill(
                label: 'Ledger Entries',
                value: '${customer.walletTransactions.length}',
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryPill({
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      constraints: const BoxConstraints(minWidth: 180),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: label,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize18,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLedgerSection({
    required AdminCustomerModel customer,
    required bool isDesktop,
  }) {
    final transactions = customer.walletTransactions;
    if (transactions.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: BaseText(
          value: 'No dummy wallet transactions available.',
          showTranslation: false,
          textAlign: TextAlign.center,
          style: regularTextStyle(
            fontSize: fontSize13,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

    if (!isDesktop) {
      return Column(
        children: transactions.map((tx) {
          final sign = tx.type.isCredit ? '+' : '-';
          final amountColor =
              tx.type.isCredit ? AppColors.delivered : AppColors.error;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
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
                  children: [
                    _txTypeBadge(tx),
                    const Spacer(),
                    BaseText(
                      value: '$sign${formatAdminInr(tx.amountInr)}',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize15,
                        color: amountColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                BaseText(
                  value: tx.description,
                  showTranslation: false,
                  style: mediumTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (tx.referenceNote != null) ...[
                  const SizedBox(height: 4),
                  BaseText(
                    value: 'Reference: ${tx.referenceNote}',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    BaseText(
                      value: tx.dateLabel,
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    BaseText(
                      value:
                          'Resulting Bal: ${formatAdminInr(tx.resultingBalanceInr)}',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: AppColors.background,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              child: Row(
                children: [
                  SizedBox(width: 170, child: _headerLabel('Date')),
                  SizedBox(width: 155, child: _headerLabel('Type')),
                  Expanded(child: _headerLabel('Description / Reason')),
                  SizedBox(width: 120, child: _headerLabel('Amount', alignEnd: true)),
                  SizedBox(
                    width: 140,
                    child: _headerLabel('Resulting Bal', alignEnd: true),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            ...transactions.asMap().entries.map((entry) {
              final index = entry.key;
              final tx = entry.value;
              final sign = tx.type.isCredit ? '+' : '-';
              final amountColor =
                  tx.type.isCredit ? AppColors.delivered : AppColors.error;

              return Container(
                key: Key('admin_wallet_tx_${tx.id}'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  border: index == transactions.length - 1
                      ? null
                      : const Border(
                          bottom: BorderSide(color: AppColors.border),
                        ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 170,
                      child: BaseText(
                        value: tx.dateLabel,
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 155,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _txTypeBadge(tx),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BaseText(
                              value: tx.description,
                              showTranslation: false,
                              style: mediumTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            if (tx.referenceNote != null)
                              BaseText(
                                value: 'Reference: ${tx.referenceNote}',
                                showTranslation: false,
                                style: regularTextStyle(
                                  fontSize: fontSize11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 120,
                      child: BaseText(
                        value: '$sign${formatAdminInr(tx.amountInr)}',
                        showTranslation: false,
                        textAlign: TextAlign.right,
                        style: boldTextStyle(
                          fontSize: fontSize13,
                          color: amountColor,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 140,
                      child: BaseText(
                        value: formatAdminInr(tx.resultingBalanceInr),
                        showTranslation: false,
                        textAlign: TextAlign.right,
                        style: semiBoldTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _txTypeBadge(AdminCustomerWalletTransaction tx) {
    final color = tx.type.isCredit ? AppColors.delivered : AppColors.error;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: BaseText(
        value: tx.type.label,
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize11,
          color: color,
        ),
      ),
    );
  }

  Widget _headerLabel(String text, {bool alignEnd = false}) {
    return BaseText(
      value: text,
      showTranslation: false,
      textAlign: alignEnd ? TextAlign.right : TextAlign.left,
      style: boldTextStyle(
        fontSize: fontSize12,
        color: AppColors.textSecondary,
      ),
    );
  }
}
