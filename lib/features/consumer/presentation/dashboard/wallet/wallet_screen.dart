import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../../models/consumer_models.dart';
import '../../widgets/consumer_dashboard_widgets.dart';
import 'wallet_controller.dart';

class ConsumerWalletScreen extends BaseView<ConsumerWalletController> {
  ConsumerWalletScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  Widget body(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value &&
                controller.overview.value.transactions.isEmpty &&
                controller.errorMessage.value == null) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (controller.errorMessage.value != null &&
                controller.overview.value.transactions.isEmpty) {
              return _buildErrorState(controller.errorMessage.value!);
            }

            final overview = controller.overview.value;
            return RefreshIndicator(
              color: AppColors.primary,
              onRefresh: controller.loadWallet,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildBalanceCard(overview),
                        const SizedBox(height: 14),
                        _buildPhaseNoticeBanner(),
                        const SizedBox(height: 16),
                        _buildActionsRow(),
                        const SizedBox(height: 18),
                        _buildRecentTransactionsSection(overview.transactions),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BaseText(
                    value: 'My Wallet',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize20,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  BaseText(
                    value:
                        'Actual prepaid balance and historical wallet ledger.',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(WalletOverview overview) {
    return ConsumerDashboardCard(
      backgroundColor: AppColors.primary,
      borderColor: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: BaseText(
                  value: 'Wallet Balance',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.surface.withValues(alpha: 0.9),
                  ),
                ),
              ),
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  size: 20,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          BaseText(
            value: InrFormatter.formatPaise(overview.balancePaise),
            showTranslation: false,
            style: extraBoldTextStyle(
              fontSize: fontSize32,
              color: AppColors.surface,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: 'Separate from pending order amounts due. New orders do not debit wallet balance.',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.surface.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhaseNoticeBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.info,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BaseText(
              value: 'Online wallet recharge and online payment are not enabled in this phase.',
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize12,
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsRow() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 44,
            child: OutlinedButton.icon(
              key: const Key('wallet_history_button'),
              onPressed: controller.openTransactionHistory,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.receipt_long_outlined, size: 18),
              label: const Text('History'),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SizedBox(
            height: 44,
            child: OutlinedButton.icon(
              key: const Key('wallet_statement_button'),
              onPressed: controller.openMonthlyStatement,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textPrimary,
                side: const BorderSide(color: AppColors.border),
                backgroundColor: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.calendar_month_outlined, size: 18),
              label: const Text('Statement'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentTransactionsSection(List<WalletTransactionRecord> txs) {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: BaseText(
                  value: 'Recent Wallet Transactions',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (txs.isNotEmpty)
                TextButton(
                  onPressed: controller.openTransactionHistory,
                  child: const Text('See All'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (txs.isEmpty)
            BaseText(
              value: 'No wallet transactions recorded yet.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            )
          else
            ...txs.take(5).map((tx) {
              final color = tx.isCredit
                  ? AppColors.walletCredit
                  : AppColors.walletDebit;
              final sign = tx.isCredit ? '+' : '-';
              return InkWell(
                onTap: () => controller.openTransactionDetails(tx),
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BaseText(
                              value: tx.displayType,
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize14,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            BaseText(
                              value:
                                  '${tx.reason} • ${IstTimeUtils.formatDisplayDateTime(tx.createdAt)}',
                              showTranslation: false,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: regularTextStyle(
                                fontSize: fontSize12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      BaseText(
                        value:
                            '$sign${InrFormatter.formatPaise(tx.amountPaise.abs())}',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize14,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildErrorState(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConsumerDashboardCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 36,
                color: AppColors.error,
              ),
              const SizedBox(height: 10),
              BaseText(
                value: msg,
                showTranslation: false,
                textAlign: TextAlign.center,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              AppButton(
                text: 'Retry',
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                borderRadius: 12,
                backgroundColor: AppColors.primary,
                textColor: AppColors.surface,
                onPressed: controller.loadWallet,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
