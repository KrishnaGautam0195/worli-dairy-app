import 'package:flutter/material.dart';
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
import 'edit_profile_controller.dart';

class ConsumerEditProfileScreen
    extends BaseView<ConsumerEditProfileController> {
  ConsumerEditProfileScreen({super.key});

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
        value: 'Edit Profile',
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
                  title: 'Profile Preview Updated',
                  message:
                      'Entered name "${controller.nameController.text.trim()}" is shown in static UI preview. Account updates will sync once connected to the backend.',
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ViewForTextField(
                          fieldLabel: 'Full Name',
                          child: AppTextField(
                            key: const Key('edit_profile_name_field'),
                            controller: controller.nameController,
                            hintText: 'Enter your full name',
                            keyboardType: TextInputType.name,
                            textInputAction: TextInputAction.done,
                            textLengthLimit: 50,
                            filled: true,
                            fillColor: AppColors.inputBackground,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                            validateText: controller.nameError.value,
                            isShowError: controller.nameError.value.isNotEmpty,
                            onChanged: controller.onNameChanged,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ViewForTextField(
                          fieldLabel: 'Registered Phone Number (Read-only)',
                          child: AppTextField(
                            key: const Key('edit_profile_phone_field'),
                            controller: controller.phoneController,
                            readOnly: true,
                            filled: true,
                            fillColor: AppColors.background,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    key: const Key('edit_profile_save_button'),
                    text: 'Save Changes',
                    width: double.infinity,
                    height: 48,
                    borderRadius: 12,
                    backgroundColor: AppColors.primary,
                    textColor: AppColors.surface,
                    onPressed: controller.saveChanges,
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
