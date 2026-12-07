import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.accent),
                  ),
                  child: BaseText(
                    value:
                        'Optional Feature Preview — Statement totals will populate from backend records later.',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ConsumerDashboardCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Obx(
                    () => Row(
                      children: [
                        IconButton(
                          key: const Key('statement_prev_month'),
                          onPressed: controller.previousMonth,
                          icon: const Icon(
                            Icons.chevron_left_rounded,
                            color: AppColors.textPrimary,
                          ),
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
                          key: const Key('statement_next_month'),
                          onPressed: controller.nextMonth,
                          icon: const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ConsumerDashboardCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BaseText(
                        value: 'Statement Totals Placeholder',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize16,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _totalRow(
                        'Total Credits',
                        '₹—',
                        AppColors.walletCredit,
                      ),
                      _totalRow(
                        'Total Debits',
                        '₹—',
                        AppColors.walletDebit,
                      ),
                      const Divider(height: 16, color: AppColors.border),
                      _totalRow(
                        'Closing Balance',
                        '₹—',
                        AppColors.primary,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ConsumerDashboardCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BaseText(
                        value: 'Transaction Summary',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize16,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      BaseText(
                        value:
                            'Monthly delivery deductions, wallet recharges, and offer credit lines for the selected month will be summarized here.',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _totalRow(String label, String value, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: BaseText(
              value: label,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
