import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/consumer_models.dart';
import '../widgets/consumer_dashboard_widgets.dart';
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
        value: 'Order Details',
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
        final order = controller.order.value;
        if (order == null) {
          return Center(
            child: BaseText(
              value: 'Order details are unavailable.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize14,
                color: AppColors.textSecondary,
              ),
            ),
          );
        }

        return SingleChildScrollView(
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
                        BaseText(
                          value: order.productName,
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        BaseText(
                          value:
                              '${order.sourceLabel}  •  Qty ${order.quantity} ${order.productUnit}',
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Divider(height: 1, color: AppColors.border),
                        const SizedBox(height: 14),
                        _row(
                          'Delivery Date',
                          IstTimeUtils.formatDisplayDate(order.deliveryDate),
                        ),
                        _row(
                          'Fulfillment Status',
                          order.fulfillmentStatus.label,
                        ),
                        _row('Payment Status', order.paymentStatus.label),
                        _row(
                          'Total Amount',
                          InrFormatter.formatPaise(order.totalAmountPaise),
                        ),
                        _row(
                          'Amount Due',
                          order.paymentStatus == OrderPaymentStatus.notRequired
                              ? InrFormatter.formatPaise(0)
                              : InrFormatter.formatPaise(order.amountDuePaise),
                        ),
                        if (order.deliveryAddressSummary != null &&
                            order.deliveryAddressSummary!.isNotEmpty)
                          _row(
                            'Delivery Address',
                            order.deliveryAddressSummary!,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: order.paymentStatus.color.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: order.paymentStatus.color.withValues(alpha: 0.3),
                      ),
                    ),
                    child: BaseText(
                      value: order.paymentStatus.explanation,
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textPrimary,
                        height: 1.4,
                      ),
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
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 136,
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
