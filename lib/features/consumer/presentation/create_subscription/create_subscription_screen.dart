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
import 'create_subscription_controller.dart';

class ConsumerCreateSubscriptionScreen
    extends BaseView<ConsumerCreateSubscriptionController> {
  ConsumerCreateSubscriptionScreen({super.key});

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
        value: 'Create Subscription',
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

        final confirmation = controller.confirmationResult.value;
        if (confirmation != null) {
          final product = controller.selectedProduct.value!;
          final effective =
              confirmation.effectiveDate ?? controller.startDate.value;
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SubscriptionConfirmationCard(
                  title: 'Subscription Created',
                  message:
                      '${product.productName} (${controller.quantity.value} × ${product.unit}) • ${controller.selectedFrequency.value.label}. Effective date: ${IstTimeUtils.formatDisplayDate(effective)}.',
                  onDone: controller.done,
                ),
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
                  _buildProductSection(),
                  const SizedBox(height: 16),
                  _buildAddressSection(),
                  const SizedBox(height: 16),
                  _buildQuantitySection(),
                  const SizedBox(height: 16),
                  _buildFrequencySection(),
                  const SizedBox(height: 16),
                  _buildStartDateSection(context),
                  const SizedBox(height: 16),
                  _buildCutoffCard(),
                  if (controller.submitError.value != null) ...[
                    const SizedBox(height: 14),
                    _buildErrorBanner(controller.submitError.value!),
                  ],
                  const SizedBox(height: 20),
                  AppButton(
                    key: const Key('create_subscription_confirm_button'),
                    text: 'Confirm Subscription',
                    width: double.infinity,
                    height: 48,
                    borderRadius: 12,
                    backgroundColor: AppColors.primary,
                    textColor: AppColors.surface,
                    isLoading: controller.isSubmitting.value,
                    onPressed: controller.isSubmitting.value
                        ? () {}
                        : controller.confirmSubscription,
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildProductSection() {
    if (controller.products.isEmpty) {
      return ConsumerDashboardCard(
        child: BaseText(
          value: 'No active products are available for subscription.',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize13,
            color: AppColors.textSecondary,
          ),
        ),
      );
    }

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
            key: const Key('create_subscription_product_dropdown'),
            initialValue: controller.selectedProduct.value,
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

  Widget _buildAddressSection() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: BaseText(
                  value: 'Delivery Address',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: controller.openManageAddresses,
                child: BaseText(
                  value: 'Manage',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (controller.addresses.isEmpty)
            OutlinedButton.icon(
              onPressed: controller.openManageAddresses,
              icon: const Icon(Icons.add_location_alt_outlined, size: 18),
              label: const Text('Add Delivery Address'),
            )
          else
            DropdownButtonFormField<ConsumerAddress>(
              key: const Key('create_subscription_address_dropdown'),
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

  Widget _buildQuantitySection() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Quantity Per Delivery',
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
                decrementKey: const Key('create_sub_decrement_button'),
                incrementKey: const Key('create_sub_increment_button'),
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
          if (controller.quantityError.value.isNotEmpty) ...[
            const SizedBox(height: 8),
            BaseText(
              value: controller.quantityError.value,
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

  Widget _buildFrequencySection() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Delivery Frequency',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: SubscriptionPlanFrequency.values.map((freq) {
              final selected = controller.selectedFrequency.value == freq;
              return ChoiceChip(
                key: Key('sub_frequency_${freq.rpcValue}'),
                label: Text(freq.label),
                selected: selected,
                selectedColor: AppColors.primary.withValues(alpha: 0.16),
                onSelected: (_) => controller.selectFrequency(freq),
              );
            }).toList(),
          ),
          if (controller.selectedFrequency.value ==
              SubscriptionPlanFrequency.selectedWeekdays) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ConsumerCreateSubscriptionController
                  .weekdayOptions
                  .entries
                  .map((entry) {
                    final selected = controller.selectedWeekdays.contains(
                      entry.key,
                    );
                    return FilterChip(
                      key: Key('sub_weekday_${entry.value}'),
                      label: Text(entry.value),
                      selected: selected,
                      selectedColor: AppColors.primary.withValues(alpha: 0.16),
                      onSelected: (_) => controller.toggleWeekday(entry.key),
                    );
                  })
                  .toList(),
            ),
            if (controller.weekdayError.value.isNotEmpty) ...[
              const SizedBox(height: 6),
              BaseText(
                value: controller.weekdayError.value,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.error,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildStartDateSection(BuildContext context) {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Start Date',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          InkWell(
            key: const Key('create_sub_start_date_button'),
            onTap: () => controller.pickStartDate(context),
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
                  Expanded(
                    child: BaseText(
                      value: IstTimeUtils.formatDisplayDate(
                        controller.startDate.value,
                      ),
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (controller.startDateError.value.isNotEmpty) ...[
            const SizedBox(height: 6),
            BaseText(
              value: controller.startDateError.value,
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

  Widget _buildCutoffCard() {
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
              value: controller.cutoffExplanation,
              showTranslation: false,
              style: regularTextStyle(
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

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: BaseText(
        value: message,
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
