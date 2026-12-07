import 'package:flutter/material.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/delivery_presentation_item.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import '../widgets/delivery_ui_widgets.dart';
import 'delivery_details_controller.dart';

class ConsumerDeliveryDetailsScreen
    extends BaseView<ConsumerDeliveryDetailsController> {
  ConsumerDeliveryDetailsScreen({super.key});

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
        value: 'Delivery Details',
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
    final item = controller.delivery;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConsumerDashboardCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          BaseText(
                            value: item.dateLabel,
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize17,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          DeliveryStatusBadge(status: item.status),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: item.status.color.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: item.status.color.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              item.status.icon,
                              size: 18,
                              color: item.status.color,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: BaseText(
                                value: item.status.defaultStatusMessage,
                                showTranslation: false,
                                style: mediumTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 14),
                      _detailRow('Delivery Date', item.dateLabel),
                      _detailRow('Time Window', item.timeWindow),
                      _detailRow('Product Name', item.productName),
                      _detailRow('Quantity', item.quantityLabel),
                      _detailRow('Unit', item.unit),
                      _detailRow('Status', item.status.label),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ConsumerDashboardCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.edit_note_rounded,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: BaseText(
                              value: 'Delivery Instructions',
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize15,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          TextButton(
                            key: const Key('details_edit_instructions_button'),
                            onPressed: controller.openDeliveryInstructions,
                            child: BaseText(
                              value: 'Edit',
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      BaseText(
                        value: item.instructionsPlaceholder,
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (item.status == DeliveryStatus.upcoming) ...[
                  const SizedBox(height: 18),
                  AppButton(
                    key: const Key('details_add_onetime_item_button'),
                    text: 'Add One-Time Item for Tomorrow',
                    width: double.infinity,
                    height: 46,
                    borderRadius: 12,
                    backgroundColor: AppColors.primary,
                    textColor: AppColors.surface,
                    onPressed: controller.openOneTimeAddon,
                  ),
                ],
              ],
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
