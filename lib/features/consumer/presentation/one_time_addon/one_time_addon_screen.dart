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
import 'one_time_addon_controller.dart';

class ConsumerOneTimeAddonScreen
    extends BaseView<ConsumerOneTimeAddonController> {
  ConsumerOneTimeAddonScreen({super.key});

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
        value: 'One-Time Add-on',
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
        if (controller.isLoading.value && controller.products.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (controller.loadError.value != null && controller.products.isEmpty) {
          return _buildLoadError(controller.loadError.value!);
        }

        final result = controller.confirmedOrder.value;
        if (result != null) {
          return _buildConfirmationView(result);
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildOneTimeNoticeBanner(),
                  const SizedBox(height: 16),
                  if (!controller.isReviewStep.value) ...[
                    _buildProductSelectionSection(),
                    const SizedBox(height: 16),
                    _buildQuantitySection(),
                    const SizedBox(height: 16),
                    _buildDateAndAddressSection(context),
                    const SizedBox(height: 16),
                    _buildOfferSection(),
                    const SizedBox(height: 16),
                    _buildSummaryCard(),
                    if (controller.submitError.value != null) ...[
                      const SizedBox(height: 14),
                      _buildErrorBanner(controller.submitError.value!),
                    ],
                    const SizedBox(height: 18),
                    AppButton(
                      key: const Key('addon_review_button'),
                      text: 'Review Add-on Order',
                      width: double.infinity,
                      height: 48,
                      borderRadius: 12,
                      backgroundColor: AppColors.primary,
                      textColor: AppColors.surface,
                      onPressed: controller.reviewAddon,
                    ),
                  ] else ...[
                    _buildSummaryCard(),
                    if (controller.submitError.value != null) ...[
                      const SizedBox(height: 14),
                      _buildErrorBanner(controller.submitError.value!),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 46,
                            child: OutlinedButton(
                              onPressed: controller.isSubmitting.value
                                  ? null
                                  : controller.backToEdit,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.textPrimary,
                                side: const BorderSide(color: AppColors.border),
                                backgroundColor: AppColors.surface,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: BaseText(
                                value: 'Edit',
                                showTranslation: false,
                                style: semiBoldTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppButton(
                            key: const Key('addon_confirm_button'),
                            text: 'Confirm Add-on',
                            height: 46,
                            borderRadius: 12,
                            backgroundColor: AppColors.primary,
                            textColor: AppColors.surface,
                            isLoading: controller.isSubmitting.value,
                            onPressed: controller.isSubmitting.value
                                ? () {}
                                : controller.confirmAddon,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildConfirmationView(AddonOrderResult result) {
    final isNoPayment = result.paymentStatus == OrderPaymentStatus.notRequired;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ConsumerDashboardCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 46,
                  color: AppColors.delivered,
                ),
                const SizedBox(height: 12),
                BaseText(
                  value: 'Add-on Order Confirmed',
                  showTranslation: false,
                  textAlign: TextAlign.center,
                  style: boldTextStyle(
                    fontSize: fontSize18,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                _summaryRow(
                  'Product',
                  '${result.productName} × ${result.quantity} (${result.unit})',
                ),
                _summaryRow(
                  'Delivery Date',
                  IstTimeUtils.formatDisplayDate(result.deliveryDate),
                ),
                _summaryRow(
                  'Order Amount',
                  InrFormatter.formatPaise(result.totalAmountPaise),
                ),
                _summaryRow('Payment Status', result.paymentStatus.label),
                _summaryRow(
                  'Amount Due',
                  isNoPayment
                      ? InrFormatter.formatPaise(0)
                      : InrFormatter.formatPaise(result.amountDuePaise),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: result.paymentStatus.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: result.paymentStatus.color.withValues(alpha: 0.3),
                    ),
                  ),
                  child: BaseText(
                    value: isNoPayment
                        ? 'Zero-payable offer applied: no payment is required for this order.'
                        : result.paymentStatus == OrderPaymentStatus.pending
                        ? 'Recorded as Payment Pending (${InrFormatter.formatPaise(result.amountDuePaise)} due). Wallet balance was not debited.'
                        : result.paymentStatus.explanation,
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textPrimary,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  key: const Key('addon_done_button'),
                  text: 'Done',
                  width: double.infinity,
                  height: 46,
                  borderRadius: 12,
                  backgroundColor: AppColors.primary,
                  textColor: AppColors.surface,
                  onPressed: controller.done,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOneTimeNoticeBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.accent),
      ),
      child: BaseText(
        value:
            '${controller.cutoffExplanation} New add-on orders do not debit your wallet automatically.',
        showTranslation: false,
        style: regularTextStyle(
          fontSize: fontSize12,
          color: AppColors.textPrimary,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildProductSelectionSection() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Select Product',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<ConsumerProduct>(
            key: const Key('addon_product_dropdown'),
            initialValue: controller.selectedProduct.value,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.inputBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
            items: controller.products
                .map(
                  (p) => DropdownMenuItem(
                    value: p,
                    child: Text(
                      '${p.productName} (${p.unit}) — ${p.formattedPrice}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: (p) {
              if (p != null) controller.selectProduct(p);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuantitySection() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Quantity',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SubscriptionQuantityStepper(
                quantity: controller.quantity.value,
                decrementKey: const Key('addon_decrement_button'),
                incrementKey: const Key('addon_increment_button'),
                onDecrement: controller.decrementQuantity,
                onIncrement: controller.incrementQuantity,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BaseText(
                  value: controller.selectedProduct.value?.unit ?? '',
                  showTranslation: false,
                  style: mediumTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateAndAddressSection(BuildContext context) {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Delivery Date & Address',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            key: const Key('addon_date_button'),
            onTap: () => controller.pickDeliveryDate(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.inputBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  BaseText(
                    value: IstTimeUtils.formatDisplayDate(
                      controller.deliveryDate.value ??
                          controller.earliestEligibleDate,
                    ),
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (controller.dateError.value.isNotEmpty) ...[
            const SizedBox(height: 6),
            BaseText(
              value: controller.dateError.value,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.error,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: BaseText(
                  value: 'Delivery Address',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: controller.openManageAddresses,
                child: const Text('Manage'),
              ),
            ],
          ),
          if (controller.addresses.isEmpty)
            OutlinedButton.icon(
              onPressed: controller.openManageAddresses,
              icon: const Icon(Icons.add_location_alt_outlined, size: 18),
              label: const Text('Add Delivery Address'),
            )
          else
            DropdownButtonFormField<ConsumerAddress>(
              key: const Key('addon_address_dropdown'),
              initialValue: controller.selectedAddress.value,
              isExpanded: true,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.inputBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
              items: controller.addresses
                  .map(
                    (a) => DropdownMenuItem(
                      value: a,
                      child: Text(
                        '${a.recipientName}: ${a.formattedSingleLine}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (a) {
                if (a != null) controller.selectAddress(a);
              },
            ),
          if (controller.addressError.value.isNotEmpty) ...[
            const SizedBox(height: 6),
            BaseText(
              value: controller.addressError.value,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOfferSection() {
    if (controller.availableOffers.isEmpty) return const SizedBox.shrink();

    final preview = controller.offerPreview.value;
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Apply Available Offer (Optional)',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<ConsumerOffer?>(
            key: const Key('addon_offer_dropdown'),
            initialValue: controller.selectedOffer.value,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.inputBackground,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
            items: [
              const DropdownMenuItem<ConsumerOffer?>(
                value: null,
                child: Text('No offer selected'),
              ),
              ...controller.availableOffers.map(
                (offer) => DropdownMenuItem<ConsumerOffer?>(
                  value: offer,
                  child: Text(
                    '${offer.name} (${offer.benefitSummary})',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
            onChanged: controller.selectOffer,
          ),
          if (controller.isPreviewingOffer.value) ...[
            const SizedBox(height: 10),
            const LinearProgressIndicator(color: AppColors.primary),
          ] else if (preview != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: preview.isEligible
                    ? AppColors.delivered.withValues(alpha: 0.08)
                    : AppColors.error.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: BaseText(
                value: preview.isEligible
                    ? 'Server Preview: Gross ${InrFormatter.formatPaise(preview.grossAmountPaise)}, Discount ${InrFormatter.formatPaise(preview.discountAmountPaise)}, Final Payable ${InrFormatter.formatPaise(preview.finalPayablePaise)}.'
                    : (preview.reason ??
                          'Selected offer is not eligible for this order.'),
                showTranslation: false,
                style: mediumTextStyle(
                  fontSize: fontSize12,
                  color: preview.isEligible
                      ? AppColors.delivered
                      : AppColors.error,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final product = controller.selectedProduct.value;
    final preview = controller.offerPreview.value;
    final grossPaise =
        preview?.grossAmountPaise ??
        ((product?.pricePaise ?? 0) * controller.quantity.value);
    final finalPaise = (preview != null && preview.isEligible)
        ? preview.finalPayablePaise
        : grossPaise;

    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Order Summary',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          _summaryRow(
            'Product',
            product != null
                ? '${product.productName} (${product.unit})'
                : 'None selected',
          ),
          _summaryRow('Quantity', '${controller.quantity.value}'),
          _summaryRow(
            'Delivery Date',
            IstTimeUtils.formatDisplayDate(
              controller.deliveryDate.value ?? controller.earliestEligibleDate,
            ),
          ),
          _summaryRow('Gross Amount', InrFormatter.formatPaise(grossPaise)),
          if (preview != null &&
              preview.isEligible &&
              preview.discountAmountPaise > 0)
            _summaryRow(
              'Offer Discount',
              '-${InrFormatter.formatPaise(preview.discountAmountPaise)}',
            ),
          _summaryRow(
            'Estimated Payable',
            InrFormatter.formatPaise(finalPaise),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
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

  Widget _buildErrorBanner(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: BaseText(
        value: text,
        showTranslation: false,
        style: mediumTextStyle(fontSize: fontSize13, color: AppColors.error),
      ),
    );
  }

  Widget _buildLoadError(String message) {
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
                value: message,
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
                onPressed: controller.loadFormDependencies,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
