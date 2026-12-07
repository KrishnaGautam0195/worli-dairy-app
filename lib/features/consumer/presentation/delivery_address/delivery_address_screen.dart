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
import '../widgets/consumer_dashboard_widgets.dart';
import '../widgets/subscription_ui_widgets.dart';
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
        value: 'Delivery Address',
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
        if (controller.isSaved.value) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: SubscriptionConfirmationCard(
                  title: 'Address Preview Saved',
                  message:
                      '${controller.houseController.text.trim()}, ${controller.streetController.text.trim()}, ${controller.cityController.text.trim()} - ${controller.pinCodeController.text.trim()}. Address verification and saving will connect to the backend later.',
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
                  ConsumerDashboardCard(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 22,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BaseText(
                                value: 'Current Address Placeholder',
                                showTranslation: false,
                                style: semiBoldTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              BaseText(
                                value:
                                    'Saved address details will load from the backend.',
                                showTranslation: false,
                                style: regularTextStyle(
                                  fontSize: fontSize12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ConsumerDashboardCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ViewForTextField(
                          fieldLabel: 'House / Flat Number',
                          child: AppTextField(
                            key: const Key('address_house_field'),
                            controller: controller.houseController,
                            hintText: 'E.g. Flat 402, B-Wing',
                            textLengthLimit: 50,
                            filled: true,
                            fillColor: AppColors.inputBackground,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            validateText: controller.houseError.value,
                            isShowError: controller.houseError.value.isNotEmpty,
                            onChanged: controller.clearHouseError,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ViewForTextField(
                          fieldLabel: 'Street / Locality',
                          child: AppTextField(
                            key: const Key('address_street_field'),
                            controller: controller.streetController,
                            hintText: 'E.g. Worli Sea Face Road',
                            textLengthLimit: 80,
                            filled: true,
                            fillColor: AppColors.inputBackground,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            validateText: controller.streetError.value,
                            isShowError:
                                controller.streetError.value.isNotEmpty,
                            onChanged: controller.clearStreetError,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ViewForTextField(
                          fieldLabel: 'Landmark (Optional)',
                          child: AppTextField(
                            key: const Key('address_landmark_field'),
                            controller: controller.landmarkController,
                            hintText: 'Nearby landmark',
                            textLengthLimit: 80,
                            filled: true,
                            fillColor: AppColors.inputBackground,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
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
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 14,
                                  ),
                                  validateText: controller.cityError.value,
                                  isShowError:
                                      controller.cityError.value.isNotEmpty,
                                  onChanged: controller.clearCityError,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ViewForTextField(
                                fieldLabel: 'PIN Code',
                                child: AppTextField(
                                  key: const Key('address_pin_field'),
                                  controller: controller.pinCodeController,
                                  hintText: '6 digits',
                                  keyboardType: TextInputType.number,
                                  textInputAction: TextInputAction.done,
                                  textLengthLimit: 6,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  filled: true,
                                  fillColor: AppColors.inputBackground,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 14,
                                  ),
                                  validateText: controller.pinError.value,
                                  isShowError:
                                      controller.pinError.value.isNotEmpty,
                                  onChanged: controller.clearPinError,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 46,
                          child: OutlinedButton(
                            onPressed: controller.cancelEdit,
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
                          text: 'Save',
                          height: 46,
                          borderRadius: 12,
                          backgroundColor: AppColors.primary,
                          textColor: AppColors.surface,
                          onPressed: controller.saveAddress,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
