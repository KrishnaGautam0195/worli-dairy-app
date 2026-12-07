import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_profile_presentation_data.dart';

/// Top header card displaying rider avatar placeholder, identity, phone, and status.
class RiderProfileHeaderCard extends StatelessWidget {
  const RiderProfileHeaderCard({
    super.key,
    required this.profile,
  });

  final RiderProfilePresentationData profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.14),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.delivery_dining_rounded,
              color: AppColors.textPrimary,
              size: 32,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: BaseText(
                        value: profile.fullName,
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize18,
                          color: AppColors.surface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.delivered,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.surface.withValues(alpha: 0.35),
                        ),
                      ),
                      child: BaseText(
                        value: profile.accountStatus,
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.surface,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                BaseText(
                  value: profile.riderId,
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 2),
                BaseText(
                  value: profile.phoneNumber,
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.surface.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Organized personal details card with presentation-only Edit Profile action.
class RiderPersonalInfoCard extends StatelessWidget {
  const RiderPersonalInfoCard({
    super.key,
    required this.profile,
    required this.onEditProfile,
  });

  final RiderProfilePresentationData profile;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: BaseText(
                  value: 'Personal Information',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize16,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              OutlinedButton.icon(
                key: const Key('rider_edit_profile_button'),
                onPressed: onEditProfile,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: Text(
                  'Edit Profile',
                  style: semiBoldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ProfileInfoRow(
            icon: Icons.person_outline_rounded,
            label: 'Full name',
            value: profile.fullName,
          ),
          const Divider(height: 18, color: AppColors.border),
          _ProfileInfoRow(
            icon: Icons.phone_outlined,
            label: 'Phone number',
            value: profile.phoneNumber,
          ),
          const Divider(height: 18, color: AppColors.border),
          _ProfileInfoRow(
            icon: Icons.email_outlined,
            label: 'Email address',
            value: profile.email,
          ),
          const Divider(height: 18, color: AppColors.border),
          _ProfileInfoRow(
            icon: Icons.badge_outlined,
            label: 'Rider ID',
            value: profile.riderId,
          ),
          const Divider(height: 18, color: AppColors.border),
          _ProfileInfoRow(
            icon: Icons.location_on_outlined,
            label: 'Assigned delivery area',
            value: profile.assignedArea,
          ),
          const Divider(height: 18, color: AppColors.border),
          _ProfileInfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Joining date',
            value: profile.joiningDate,
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BaseText(
                value: label,
                showTranslation: false,
                style: mediumTextStyle(
                  fontSize: fontSize11,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              BaseText(
                value: value,
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize14,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Account and app settings group card.
class RiderSettingsCard extends StatelessWidget {
  const RiderSettingsCard({
    super.key,
    required this.onNotificationPreferences,
    required this.onHelpAndSupport,
    required this.onAboutWorliDairy,
    required this.onPrivacyPolicy,
    required this.onTermsAndConditions,
  });

  final VoidCallback onNotificationPreferences;
  final VoidCallback onHelpAndSupport;
  final VoidCallback onAboutWorliDairy;
  final VoidCallback onPrivacyPolicy;
  final VoidCallback onTermsAndConditions;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: BaseText(
              value: 'Account & App Settings',
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize16,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          _SettingsTile(
            tileKey: const Key('rider_setting_notifications'),
            icon: Icons.notifications_outlined,
            title: 'Notification preferences',
            onTap: onNotificationPreferences,
          ),
          const Divider(height: 1, color: AppColors.border),
          _SettingsTile(
            tileKey: const Key('rider_setting_support'),
            icon: Icons.support_agent_rounded,
            title: 'Help & Support',
            onTap: onHelpAndSupport,
          ),
          const Divider(height: 1, color: AppColors.border),
          _SettingsTile(
            tileKey: const Key('rider_setting_about'),
            icon: Icons.storefront_outlined,
            title: 'About Worli Dairy',
            onTap: onAboutWorliDairy,
          ),
          const Divider(height: 1, color: AppColors.border),
          _SettingsTile(
            tileKey: const Key('rider_setting_privacy'),
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: onPrivacyPolicy,
          ),
          const Divider(height: 1, color: AppColors.border),
          _SettingsTile(
            tileKey: const Key('rider_setting_terms'),
            icon: Icons.description_outlined,
            title: 'Terms & Conditions',
            onTap: onTermsAndConditions,
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.tileKey,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final Key tileKey;
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: tileKey,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: BaseText(
                value: title,
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize14,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet form for presentation-only Edit Profile state updates.
class RiderEditProfileSheet extends StatefulWidget {
  const RiderEditProfileSheet({
    super.key,
    required this.initialProfile,
    required this.onSave,
    required this.onCancel,
  });

  final RiderProfilePresentationData initialProfile;
  final ValueChanged<RiderProfilePresentationData> onSave;
  final VoidCallback onCancel;

  @override
  State<RiderEditProfileSheet> createState() => _RiderEditProfileSheetState();
}

class _RiderEditProfileSheetState extends State<RiderEditProfileSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _areaController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialProfile.fullName,
    );
    _phoneController = TextEditingController(
      text: widget.initialProfile.phoneNumber,
    );
    _emailController = TextEditingController(text: widget.initialProfile.email);
    _areaController = TextEditingController(
      text: widget.initialProfile.assignedArea,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  void _handleSave() {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final area = _areaController.text.trim();

    widget.onSave(
      widget.initialProfile.copyWith(
        fullName: name.isEmpty ? widget.initialProfile.fullName : name,
        phoneNumber: phone.isEmpty ? widget.initialProfile.phoneNumber : phone,
        email: email.isEmpty ? widget.initialProfile.email : email,
        assignedArea: area.isEmpty ? widget.initialProfile.assignedArea : area,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BaseText(
              value: 'Edit Profile',
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize18,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            BaseText(
              value: 'Local UI state preview only — changes do not sync to a server.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _EditField(
                      fieldKey: const Key('edit_rider_name_field'),
                      controller: _nameController,
                      label: 'Full name',
                    ),
                    const SizedBox(height: 10),
                    _EditField(
                      fieldKey: const Key('edit_rider_phone_field'),
                      controller: _phoneController,
                      label: 'Phone number',
                    ),
                    const SizedBox(height: 10),
                    _EditField(
                      fieldKey: const Key('edit_rider_email_field'),
                      controller: _emailController,
                      label: 'Email address',
                    ),
                    const SizedBox(height: 10),
                    _EditField(
                      fieldKey: const Key('edit_rider_area_field'),
                      controller: _areaController,
                      label: 'Assigned delivery area',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: OutlinedButton(
                      key: const Key('edit_profile_cancel_button'),
                      onPressed: widget.onCancel,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'Cancel',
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
                    key: const Key('edit_profile_save_button'),
                    text: 'Save',
                    height: 46,
                    borderRadius: 12,
                    onPressed: _handleSave,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EditField extends StatelessWidget {
  const _EditField({
    required this.fieldKey,
    required this.controller,
    required this.label,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: fieldKey,
      controller: controller,
      style: mediumTextStyle(
        fontSize: fontSize14,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: regularTextStyle(
          fontSize: fontSize13,
          color: AppColors.textSecondary,
        ),
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
    );
  }
}

/// Presentation-only notification preferences bottom sheet.
class RiderNotificationPreferencesSheet extends StatelessWidget {
  const RiderNotificationPreferencesSheet({
    super.key,
    required this.routeAlertsEnabled,
    required this.shiftRemindersEnabled,
    required this.stockUpdatesEnabled,
    required this.onClose,
  });

  final RxBool routeAlertsEnabled;
  final RxBool shiftRemindersEnabled;
  final RxBool stockUpdatesEnabled;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Material(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Notification preferences',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize18,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                BaseText(
                  value:
                      'Local UI toggles only — no push notification service connected.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppColors.primary,
                  title: BaseText(
                    value: 'Route assignment alerts',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  value: routeAlertsEnabled.value,
                  onChanged: (v) => routeAlertsEnabled.value = v,
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppColors.primary,
                  title: BaseText(
                    value: 'Early-morning shift reminders',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  value: shiftRemindersEnabled.value,
                  onChanged: (v) => shiftRemindersEnabled.value = v,
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppColors.primary,
                  title: BaseText(
                    value: 'Hub stock dispatch updates',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  value: stockUpdatesEnabled.value,
                  onChanged: (v) => stockUpdatesEnabled.value = v,
                ),
                const SizedBox(height: 12),
                AppButton(
                  text: 'Close',
                  height: 46,
                  borderRadius: 12,
                  onPressed: onClose,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Static skeleton placeholder for Profile loading preview.
class RiderProfileLoadingPlaceholder extends StatelessWidget {
  const RiderProfileLoadingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: 'Profile loading placeholder',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: 'Static skeleton preview while rider profile loads.',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          const AppShimmer(height: 92, borderRadius: 14),
          const SizedBox(height: 12),
          const AppShimmer(height: 200, borderRadius: 14),
        ],
      ),
    );
  }
}
