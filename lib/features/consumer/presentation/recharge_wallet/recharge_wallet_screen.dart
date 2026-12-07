import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_fields.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/wallet_presentation_item.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import 'recharge_wallet_controller.dart';

class ConsumerRechargeWalletScreen
    extends BaseView<ConsumerRechargeWalletController> {
  ConsumerRechargeWalletScreen({super.key});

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
        value: 'Recharge Wallet',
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
                _buildAmountSection(),
                const SizedBox(height: 16),
                _buildPaymentMethodSection(),
                const SizedBox(height: 16),
                _buildSummarySection(),
                const SizedBox(height: 18),
                AppButton(
                  key: const Key('recharge_continue_button'),
                  text: 'Continue',
                  width: double.infinity,
                  height: 48,
                  borderRadius: 12,
                  backgroundColor: AppColors.primary,
                  textColor: AppColors.surface,
                  trailingIcon: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: AppColors.surface,
                  ),
                  onPressed: controller.continueToPayment,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountSection() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Select Recharge Amount',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: 'Sample quick amounts (UI preview only)',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  ConsumerRechargeWalletController.sampleAmounts.map((amount) {
                final isSelected = controller.selectedAmount.value == amount;
                return InkWell(
                  key: Key('recharge_amount_$amount'),
                  onTap: () => controller.selectPresetAmount(amount),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: BaseText(
                      value: '₹$amount',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize14,
                        color: isSelected
                            ? AppColors.surface
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Obx(() {
            final error = controller.amountError.value;
            return ViewForTextField(
              fieldLabel: 'Custom Amount (INR)',
              child: AppTextField(
                key: const Key('recharge_custom_amount_field'),
                controller: controller.customAmountController,
                hintText: 'Enter amount',
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                textLengthLimit: 6,
                filled: true,
                fillColor: AppColors.inputBackground,
                validateText: error,
                isShowError: error.isNotEmpty,
                onChanged: controller.onCustomAmountChanged,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 0,
                  minHeight: 48,
                ),
                prefixIcon: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  margin: const EdgeInsets.only(right: 10),
                  decoration: const BoxDecoration(
                    border: Border(
                      right: BorderSide(color: AppColors.inputBorder),
                    ),
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: BaseText(
                      value: '₹',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSection() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BaseText(
            value: 'Select Payment Method',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: 'Razorpay test mode options (UI preview only)',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => Column(
              children: WalletPaymentMethod.values.map((method) {
                final isSelected =
                    controller.selectedPaymentMethod.value == method;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    key: Key('payment_method_${method.name}'),
                    onTap: () => controller.selectPaymentMethod(method),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.07)
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color:
                              isSelected ? AppColors.primary : AppColors.border,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            height: 42,
                            width: 42,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Icon(
                              method.icon,
                              size: 22,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                BaseText(
                                  value: method.label,
                                  showTranslation: false,
                                  style: semiBoldTextStyle(
                                    fontSize: fontSize14,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                BaseText(
                                  value: method.subtitle,
                                  showTranslation: false,
                                  style: regularTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            isSelected
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 20,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.disabled,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection() {
    return ConsumerDashboardCard(
      child: Obx(
        () => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BaseText(
              value: 'Recharge Summary',
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize16,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _summaryRow('Recharge Amount', controller.formattedSelectedAmount),
            _summaryRow(
              'Payment Method',
              controller.selectedPaymentMethod.value.label,
            ),
            _summaryRow('Offer / Savings', '— (Placeholder)'),
            const Divider(height: 18, color: AppColors.border),
            _summaryRow(
              'Total Amount to Pay',
              controller.formattedSelectedAmount,
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: BaseText(
              value: label,
              showTranslation: false,
              style: isTotal
                  ? boldTextStyle(
                      fontSize: fontSize14,
                      color: AppColors.textPrimary,
                    )
                  : regularTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textSecondary,
                    ),
            ),
          ),
          BaseText(
            value: value,
            showTranslation: false,
            style: isTotal
                ? boldTextStyle(
                    fontSize: fontSize16,
                    color: AppColors.primary,
                  )
                : semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textPrimary,
                  ),
          ),
        ],
      ),
    );
  }
}
