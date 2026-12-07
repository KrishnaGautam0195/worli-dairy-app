import 'package:flutter/material.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/wallet_presentation_item.dart';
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
    final item = controller.transaction;
    final color = item.category.color;
    final prefix = item.category.isCredit ? '+' : '-';

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ConsumerDashboardCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          item.category.icon,
                          size: 24,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BaseText(
                              value: item.title,
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize16,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            BaseText(
                              value: item.category.label,
                              showTranslation: false,
                              style: mediumTextStyle(
                                fontSize: fontSize12,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ),
                      BaseText(
                        value: '$prefix ${item.amountPlaceholder}',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize20,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 14),
                  _detailRow(
                    'Transaction Type',
                    '${item.category.isCredit ? 'Credit' : 'Debit'} (${item.category.label})',
                  ),
                  _detailRow('Amount', item.amountPlaceholder),
                  _detailRow('Date & Time', item.dateTimePlaceholder),
                  _detailRow('Reference', item.referencePlaceholder),
                  const SizedBox(height: 8),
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
                          value: 'Description',
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        BaseText(
                          value: item.descriptionPlaceholder,
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.textPrimary,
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
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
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
  }
}
