import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../../models/rider_profile_presentation_data.dart';
import '../../widgets/rider_profile_widgets.dart';
import '../../widgets/rider_route_widgets.dart';
import 'profile_controller.dart';

class RiderProfileScreen extends BaseView<RiderProfileController> {
  RiderProfileScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      leading: IconButton(
        key: const Key('rider_profile_back_to_dashboard'),
        tooltip: "Back to Today's Route",
        onPressed: controller.returnToDashboard,
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textPrimary,
        ),
      ),
      title: BaseText(
        value: 'My Profile',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize22,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      top: false,
      child: Obx(() {
        final activeState = controller.viewState.value;
        final profile = controller.profile.value;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ProfileStateSelector(
                    activeState: activeState,
                    onSelected: controller.setViewState,
                  ),
                  const SizedBox(height: 14),
                  _buildStateBody(activeState, profile),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStateBody(
    RiderProfileViewState activeState,
    RiderProfilePresentationData profile,
  ) {
    switch (activeState) {
      case RiderProfileViewState.loading:
        return const RiderProfileLoadingPlaceholder();
      case RiderProfileViewState.missing:
        return Column(
          children: [
            const RiderRouteMessageStateCard(
              icon: Icons.person_off_outlined,
              title: 'Profile details unavailable',
              description:
                  'Rider profile information is currently unavailable in this preview.',
              badgeText: 'Missing Profile Placeholder',
            ),
            const SizedBox(height: 14),
            AppButton(
              text: 'Show Sample Profile',
              height: 46,
              borderRadius: 12,
              onPressed: () =>
                  controller.setViewState(RiderProfileViewState.loaded),
            ),
          ],
        );
      case RiderProfileViewState.loaded:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RiderProfileHeaderCard(profile: profile),
            const SizedBox(height: 14),
            RiderPersonalInfoCard(
              profile: profile,
              onEditProfile: controller.openEditProfileSheet,
            ),
            const SizedBox(height: 14),
            RiderSettingsCard(
              onNotificationPreferences:
                  controller.openNotificationPreferencesSheet,
              onHelpAndSupport: controller.openHelpAndSupportDialog,
              onAboutWorliDairy: controller.openAboutWorliDairyDialog,
              onPrivacyPolicy: controller.openPrivacyPolicyDialog,
              onTermsAndConditions: controller.openTermsAndConditionsDialog,
            ),
            const SizedBox(height: 18),
            AppButton(
              key: const Key('rider_logout_button'),
              text: 'Logout',
              width: double.infinity,
              height: 48,
              borderRadius: 12,
              backgroundColor: AppColors.error,
              textColor: AppColors.surface,
              leadingIcon: const Icon(
                Icons.logout_rounded,
                size: 18,
                color: AppColors.surface,
              ),
              onPressed: controller.promptLogoutConfirmation,
            ),
          ],
        );
    }
  }
}

class _ProfileStateSelector extends StatelessWidget {
  const _ProfileStateSelector({
    required this.activeState,
    required this.onSelected,
  });

  final RiderProfileViewState activeState;
  final ValueChanged<RiderProfileViewState> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: RiderProfileViewState.values.map((state) {
        final isSelected = state == activeState;
        return InkWell(
          key: Key('rider_profile_state_${state.name}'),
          onTap: () => onSelected(state),
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : AppColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
            ),
            child: BaseText(
              value: state.label,
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: isSelected ? AppColors.surface : AppColors.textPrimary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
