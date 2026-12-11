import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/consumer_models.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import 'transaction_details_controller.dart';

class ConsumerTransactionDetailsScreen
    extends BaseView<ConsumerTransactionDetailsController> {
  ConsumerTransactionDetailsScreen({super.key});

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
        value: 'Transaction Details',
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
        final tx = controller.transaction.value;
        if (tx == null) {
          return Center(
            child: BaseText(
              value: 'Transaction details unavailable.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize14,
                color: AppColors.textSecondary,
              ),
            ),
          );
        }

        final color = tx.isCredit
            ? AppColors.walletCredit
            : AppColors.walletDebit;
        final sign = tx.isCredit ? '+' : '-';

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: ConsumerDashboardCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BaseText(
                      value:
                          '$sign${InrFormatter.formatPaise(tx.amountPaise.abs())}',
                      showTranslation: false,
                      style: extraBoldTextStyle(
                        fontSize: fontSize28,
                        color: color,
                      ),
                    ),
                    const SizedBox(height: 4),
                    BaseText(
                      value: tx.displayType,
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: AppColors.border),
                    const SizedBox(height: 14),
                    _row('Reason', tx.reason),
                    _row(
                      'Balance After',
                      InrFormatter.formatPaise(tx.balanceAfterPaise),
                    ),
                    _row(
                      'Timestamp',
                      IstTimeUtils.formatDisplayDateTime(tx.createdAt),
                    ),
                    if (tx.referenceType != null)
                      _row('Reference Type', tx.referenceType!),
                    if (tx.referenceId != null)
                      _row('Reference ID', tx.referenceId!),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: BaseText(
              value: label,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: BaseText(
              value: value,
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
