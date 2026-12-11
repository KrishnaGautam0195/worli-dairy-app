import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/consumer_models.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import 'transaction_history_controller.dart';

class ConsumerTransactionHistoryScreen
    extends BaseView<ConsumerTransactionHistoryController> {
  ConsumerTransactionHistoryScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      elevation: 0,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      title: BaseText(
        value: 'Transaction History',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize18,
          color: AppColors.textPrimary,
        ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: AppColors.border),
      ),
    );
  }

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      child: Obx(() {
        if (controller.isLoading.value &&
            controller.overview.value.transactions.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (controller.errorMessage.value != null &&
            controller.overview.value.transactions.isEmpty) {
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
                      value: controller.errorMessage.value!,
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
                      onPressed: controller.loadHistory,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final txs = controller.overview.value.transactions;
        if (txs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConsumerDashboardCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      size: 36,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 10),
                    BaseText(
                      value: 'No Transactions Yet',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    BaseText(
                      value: 'Your historical wallet credits and debits will appear here.',
                      showTranslation: false,
                      textAlign: TextAlign.center,
                      style: regularTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.loadHistory,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            itemCount: txs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final tx = txs[index];
              final color = tx.isCredit
                  ? AppColors.walletCredit
                  : AppColors.walletDebit;
              final sign = tx.isCredit ? '+' : '-';
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: ConsumerDashboardCard(
                    padding: const EdgeInsets.all(14),
                    child: InkWell(
                      onTap: () => controller.openTransactionDetails(tx),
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
                                  value: tx.reason,
                                  showTranslation: false,
                                  style: regularTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                BaseText(
                                  value: IstTimeUtils.formatDisplayDateTime(
                                    tx.createdAt,
                                  ),
                                  showTranslation: false,
                                  style: regularTextStyle(
                                    fontSize: fontSize11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              BaseText(
                                value:
                                    '$sign${InrFormatter.formatPaise(tx.amountPaise.abs())}',
                                showTranslation: false,
                                style: boldTextStyle(
                                  fontSize: fontSize15,
                                  color: color,
                                ),
                              ),
                              const SizedBox(height: 2),
                              BaseText(
                                value:
                                    'Bal: ${InrFormatter.formatPaise(tx.balanceAfterPaise)}',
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
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
