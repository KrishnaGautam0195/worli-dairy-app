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
import '../../models/consumer_models.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import 'delivery_address_controller.dart';

class ConsumerDeliveryAddressScreen
    extends BaseView<ConsumerDeliveryAddressController> {
  ConsumerDeliveryAddressScreen({super.key});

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
        value: 'Delivery Addresses',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize18,
          color: AppColors.textPrimary,
        ),
      ),
      actions: [
        Obx(() {
          if (controller.showForm.value) return const SizedBox.shrink();
          return TextButton.icon(
            key: const Key('address_add_button'),
            onPressed: controller.startAddAddress,
            icon: const Icon(
              Icons.add_rounded,
              size: 18,
              color: AppColors.primary,
            ),
            label: BaseText(
              value: 'Add New',
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize13,
                color: AppColors.primary,
              ),
            ),
          );
        }),
      ],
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
            controller.addresses.isEmpty &&
            !controller.showForm.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (controller.showForm.value) {
          return _buildAddressForm();
        }

        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.loadAddresses,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (controller.successBanner.value != null) ...[
                      _buildBanner(
                        controller.successBanner.value!,
                        AppColors.delivered,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (controller.submitError.value != null) ...[
                      _buildBanner(
                        controller.submitError.value!,
                        AppColors.error,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (controller.loadError.value != null &&
                        controller.addresses.isEmpty) ...[
                      _buildErrorState(controller.loadError.value!),
                    ] else if (controller.addresses.isEmpty) ...[
                      _buildEmptyState(),
                    ] else ...[
                      ...controller.addresses.map(
                        (addr) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildAddressCard(context, addr),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildAddressCard(BuildContext context, ConsumerAddress address) {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BaseText(
                  value: address.recipientName,
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (address.isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: BaseText(
                    value: 'Default',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize11,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          BaseText(
            value: address.formattedSingleLine,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: 'Phone: ${address.phone}',
            showTranslation: false,
            style: mediumTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          if (address.deliveryInstructions != null &&
              address.deliveryInstructions!.isNotEmpty) ...[
            const SizedBox(height: 4),
            BaseText(
              value: 'Instructions: ${address.deliveryInstructions}',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.info,
              ),
            ),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if (!address.isDefault)
                TextButton(
                  key: Key('address_default_${address.id}'),
                  onPressed: controller.isSubmitting.value
                      ? null
                      : () => controller.setDefault(address),
                  child: BaseText(
                    value: 'Set Default',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              TextButton(
                key: Key('address_edit_${address.id}'),
                onPressed: controller.isSubmitting.value
                    ? null
                    : () => controller.startEditAddress(address),
                child: BaseText(
                  value: 'Edit',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              TextButton(
                key: Key('address_delete_${address.id}'),
                onPressed: controller.isSubmitting.value
                    ? null
                    : () => _confirmDelete(context, address),
                child: BaseText(
                  value: 'Delete',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ConsumerAddress address,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Address?'),
        content: Text(
          'Remove delivery address for ${address.recipientName} (${address.postalCode})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteAddress(address);
    }
  }

  Widget _buildAddressForm() {
    final isEditing = controller.editingAddressId.value != null;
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
                      value: isEditing
                          ? 'Edit Delivery Address'
                          : 'Add Delivery Address',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ViewForTextField(
                      fieldLabel: 'Recipient Name',
                      child: AppTextField(
                        key: const Key('address_recipient_field'),
                        controller: controller.recipientNameController,
                        hintText: 'Full name',
                        textLengthLimit: 60,
                        filled: true,
                        fillColor: AppColors.inputBackground,
                        validateText: controller.recipientError.value,
                        isShowError: controller.recipientError.value.isNotEmpty,
                        onChanged: (_) => controller.recipientError.value = '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ViewForTextField(
                      fieldLabel: 'Phone Number',
                      child: AppTextField(
                        key: const Key('address_phone_field'),
                        controller: controller.phoneController,
                        hintText: '10-digit mobile number or +91...',
                        keyboardType: TextInputType.phone,
                        textLengthLimit: 15,
                        filled: true,
                        fillColor: AppColors.inputBackground,
                        validateText: controller.phoneError.value,
                        isShowError: controller.phoneError.value.isNotEmpty,
                        onChanged: (_) => controller.phoneError.value = '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ViewForTextField(
                      fieldLabel: 'Address Line',
                      child: AppTextField(
                        key: const Key('address_line_field'),
                        controller: controller.addressLineController,
                        hintText: 'Flat / Building / Street / Locality',
                        textLengthLimit: 120,
                        filled: true,
                        fillColor: AppColors.inputBackground,
                        validateText: controller.addressLineError.value,
                        isShowError:
                            controller.addressLineError.value.isNotEmpty,
                        onChanged: (_) =>
                            controller.addressLineError.value = '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ViewForTextField(
                      fieldLabel: 'Landmark (Optional)',
                      child: AppTextField(
                        key: const Key('address_landmark_field'),
                        controller: controller.landmarkController,
                        hintText: 'Nearby landmark',
                        textLengthLimit: 80,
                        filled: true,
                        fillColor: AppColors.inputBackground,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ViewForTextField(
                            fieldLabel: 'City',
                            child: AppTextField(
                              key: const Key('address_city_field'),
                              controller: controller.cityController,
                              hintText: 'City',
                              textLengthLimit: 40,
                              filled: true,
                              fillColor: AppColors.inputBackground,
                              validateText: controller.cityError.value,
                              isShowError:
                                  controller.cityError.value.isNotEmpty,
                              onChanged: (_) => controller.cityError.value = '',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ViewForTextField(
                            fieldLabel: 'State',
                            child: AppTextField(
                              key: const Key('address_state_field'),
                              controller: controller.stateController,
                              hintText: 'State',
                              textLengthLimit: 40,
                              filled: true,
                              fillColor: AppColors.inputBackground,
                              validateText: controller.stateError.value,
                              isShowError:
                                  controller.stateError.value.isNotEmpty,
                              onChanged: (_) =>
                                  controller.stateError.value = '',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ViewForTextField(
                      fieldLabel: 'Postal Code',
                      child: AppTextField(
                        key: const Key('address_pin_field'),
                        controller: controller.postalCodeController,
                        hintText: '6-digit postal code',
                        keyboardType: TextInputType.number,
                        textLengthLimit: 6,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        filled: true,
                        fillColor: AppColors.inputBackground,
                        validateText: controller.postalError.value,
                        isShowError: controller.postalError.value.isNotEmpty,
                        onChanged: (_) => controller.postalError.value = '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ViewForTextField(
                      fieldLabel: 'Delivery Instructions (Optional)',
                      child: AppTextField(
                        key: const Key('address_instructions_field'),
                        controller: controller.instructionsController,
                        hintText: 'E.g. Ring the bell or leave at the door',
                        textLengthLimit: 120,
                        filled: true,
                        fillColor: AppColors.inputBackground,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: BaseText(
                            value: 'Set as default delivery address',
                            showTranslation: false,
                            style: mediumTextStyle(
                              fontSize: fontSize13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Switch.adaptive(
                          activeThumbColor: AppColors.primary,
                          value: controller.isDefaultAddress.value,
                          onChanged: (val) =>
                              controller.isDefaultAddress.value = val,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (controller.submitError.value != null) ...[
                const SizedBox(height: 12),
                _buildBanner(controller.submitError.value!, AppColors.error),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: controller.isSubmitting.value
                            ? null
                            : controller.cancelForm,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.border),
                          backgroundColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: BaseText(
                          value: 'Cancel',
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
                      key: const Key('address_save_button'),
                      text: isEditing ? 'Update' : 'Save Address',
                      height: 46,
                      borderRadius: 12,
                      backgroundColor: AppColors.primary,
                      textColor: AppColors.surface,
                      isLoading: controller.isSubmitting.value,
                      onPressed: controller.isSubmitting.value
                          ? () {}
                          : controller.saveAddress,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBanner(String message, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: BaseText(
        value: message,
        showTranslation: false,
        style: mediumTextStyle(fontSize: fontSize13, color: color),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return ConsumerDashboardCard(
      child: Column(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 34, color: AppColors.error),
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
          const SizedBox(height: 12),
          AppButton(
            text: 'Retry',
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            borderRadius: 10,
            backgroundColor: AppColors.primary,
            textColor: AppColors.surface,
            onPressed: controller.loadAddresses,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return ConsumerDashboardCard(
      child: Column(
        children: [
          const Icon(
            Icons.location_off_outlined,
            size: 34,
            color: AppColors.primary,
          ),
          const SizedBox(height: 10),
          BaseText(
            value: 'No saved delivery addresses yet.',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            text: 'Add Address',
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            borderRadius: 12,
            backgroundColor: AppColors.primary,
            textColor: AppColors.surface,
            onPressed: controller.startAddAddress,
          ),
        ],
      ),
    );
  }
}
