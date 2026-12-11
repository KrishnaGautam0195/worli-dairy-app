import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/consumer_models.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import 'monthly_statement_controller.dart';

class ConsumerMonthlyStatementScreen
    extends BaseView<ConsumerMonthlyStatementController> {
  ConsumerMonthlyStatementScreen({super.key});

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
        value: 'Monthly Statement',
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

        final txs = controller.monthTransactions;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConsumerDashboardCard(
                    child: Row(
                      children: [
                        IconButton(
                          key: const Key('statement_prev_month_button'),
                          onPressed: controller.previousMonth,
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Expanded(
                          child: BaseText(
                            value: controller.formattedMonth,
                            showTranslation: false,
                            textAlign: TextAlign.center,
                            style: boldTextStyle(
                              fontSize: fontSize16,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const Key('statement_next_month_button'),
                          onPressed: controller.nextMonth,
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ConsumerDashboardCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _row(
                          'Current Wallet Balance',
                          InrFormatter.formatPaise(
                            controller.overview.value.balancePaise,
                          ),
                        ),
                        _row(
                          'Credits (${controller.formattedMonth})',
                          InrFormatter.formatPaise(
                            controller.monthlyCreditsPaise,
                          ),
                        ),
                        _row(
                          'Debits (${controller.formattedMonth})',
                          InrFormatter.formatPaise(
                            controller.monthlyDebitsPaise,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (txs.isEmpty)
                    ConsumerDashboardCard(
                      child: BaseText(
                        value:
                            'No wallet transactions recorded for ${controller.formattedMonth}.',
                        showTranslation: false,
                        textAlign: TextAlign.center,
                        style: regularTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    ConsumerDashboardCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: txs.map((tx) {
                          final sign = tx.isCredit ? '+' : '-';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      BaseText(
                                        value: tx.displayType,
                                        showTranslation: false,
                                        style: semiBoldTextStyle(
                                          fontSize: fontSize13,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      BaseText(
                                        value:
                                            IstTimeUtils.formatDisplayDateTime(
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
                                BaseText(
                                  value:
                                      '$sign${InrFormatter.formatPaise(tx.amountPaise.abs())}',
                                  showTranslation: false,
                                  style: boldTextStyle(
                                    fontSize: fontSize13,
                                    color: tx.isCredit
                                        ? AppColors.walletCredit
                                        : AppColors.walletDebit,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: BaseText(
              value: label,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize14,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
