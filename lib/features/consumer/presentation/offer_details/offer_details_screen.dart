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
import '../widgets/subscription_ui_widgets.dart';
import 'offer_details_controller.dart';

class ConsumerOfferDetailsScreen
    extends BaseView<ConsumerOfferDetailsController> {
  ConsumerOfferDetailsScreen({super.key});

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
        value: 'Offer Details',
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
        final offer = controller.offer.value;
        if (offer == null) {
          return Center(
            child: BaseText(
              value: 'Offer details are unavailable.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize14,
                color: AppColors.textSecondary,
              ),
            ),
          );
        }

        final preview = controller.previewResult.value;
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
                          value: offer.name,
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        BaseText(
                          value: offer.benefitSummary,
                          showTranslation: false,
                          style: semiBoldTextStyle(
                            fontSize: fontSize14,
                            color: AppColors.primary,
                          ),
                        ),
                        if (offer.description != null &&
                            offer.description!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          BaseText(
                            value: offer.description!,
                            showTranslation: false,
                            style: regularTextStyle(
                              fontSize: fontSize13,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        _row(
                          'Minimum Order',
                          InrFormatter.formatPaise(offer.minimumOrderPaise),
                        ),
                        _row(
                          'Valid Until',
                          IstTimeUtils.formatDisplayDate(offer.endsAt),
                        ),
                        _row(
                          'Eligibility',
                          offer.isEligible
                              ? 'Eligible'
                              : (offer.eligibilityMessage ?? 'Not eligible'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ConsumerDashboardCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BaseText(
                          value: 'Server Offer Preview',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize15,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (controller.products.isNotEmpty) ...[
                          DropdownButtonFormField<ConsumerProduct>(
                            key: const Key('offer_preview_product_dropdown'),
                            initialValue: controller.selectedProduct.value,
                            isExpanded: true,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.inputBackground,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: AppColors.border,
                                ),
                              ),
                            ),
                            items: controller.products
                                .map(
                                  (p) => DropdownMenuItem(
                                    value: p,
                                    child: Text(
                                      '${p.productName} (${p.formattedPrice})',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (p) {
                              if (p != null) controller.selectProduct(p);
                            },
                          ),
                          const SizedBox(height: 12),
                          SubscriptionQuantityStepper(
                            quantity: controller.quantity.value,
                            onDecrement: controller.decrementQuantity,
                            onIncrement: controller.incrementQuantity,
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (controller.isLoadingPreview.value)
                          const LinearProgressIndicator(
                            color: AppColors.primary,
                          )
                        else if (controller.errorMessage.value != null)
                          BaseText(
                            value: controller.errorMessage.value!,
                            showTranslation: false,
                            style: regularTextStyle(
                              fontSize: fontSize13,
                              color: AppColors.error,
                            ),
                          )
                        else if (preview != null) ...[
                          _row(
                            'Gross Amount',
                            InrFormatter.formatPaise(preview.grossAmountPaise),
                          ),
                          _row(
                            'Server Discount',
                            InrFormatter.formatPaise(
                              preview.discountAmountPaise,
                            ),
                          ),
                          _row(
                            'Final Payable Amount',
                            InrFormatter.formatPaise(preview.finalPayablePaise),
                          ),
                          _row(
                            'Preview Status',
                            preview.isEligible
                                ? 'Eligible'
                                : (preview.reason ?? 'Not eligible'),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  AppButton(
                    key: const Key('offer_use_addon_button'),
                    text: 'Apply in One-Time Add-on Order',
                    width: double.infinity,
                    height: 46,
                    borderRadius: 12,
                    backgroundColor: AppColors.primary,
                    textColor: AppColors.surface,
                    onPressed: controller.applyInAddonOrder,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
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
