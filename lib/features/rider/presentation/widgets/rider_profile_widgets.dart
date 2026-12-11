import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_models.dart';

/// Top header card displaying server-verified Rider identity and active status.
class RiderProfileHeaderCard extends StatelessWidget {
  const RiderProfileHeaderCard({super.key, required this.profile});

  final RiderProfileDetails profile;

  @override
  Widget build(BuildContext context) {
    final badgeLabel = profile.isActive ? 'Active' : 'Inactive';
    final badgeColor = profile.isActive
        ? AppColors.delivered
        : AppColors.notDelivered;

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
                        color: badgeColor,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.surface.withValues(alpha: 0.35),
                        ),
                      ),
                      child: BaseText(
                        value: badgeLabel,
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.surface,
                        ),
                      ),
                    ),
                  ],
                ),
                if (profile.employeeCode != null &&
                    profile.employeeCode!.trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  BaseText(
                    value: 'Employee Code: ${profile.employeeCode}',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.accent,
                    ),
                  ),
                ],
                const SizedBox(height: 2),
                BaseText(
                  value: profile.phone,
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

/// Read-only Rider details card backed by `public.profiles` and `public.rider_profiles`.
class RiderPersonalInfoCard extends StatelessWidget {
  const RiderPersonalInfoCard({
    super.key,
    required this.profile,
    required this.settings,
  });

  final RiderProfileDetails profile;
  final RiderOperationalSettings settings;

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
            value: 'Rider Details',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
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
            value: profile.phone,
          ),
          const Divider(height: 18, color: AppColors.border),
          _ProfileInfoRow(
            icon: Icons.badge_outlined,
            label: 'Employee code',
            value: profile.employeeCode ?? 'Not assigned',
          ),
          const Divider(height: 18, color: AppColors.border),
          _ProfileInfoRow(
            icon: Icons.event_available_outlined,
            label: 'Shift availability',
            value: profile.availabilityStatus ?? '—',
          ),
          if (profile.vehicleInfo != null) ...[
            const Divider(height: 18, color: AppColors.border),
            _ProfileInfoRow(
              icon: Icons.two_wheeler_outlined,
              label: 'Vehicle info',
              value: profile.vehicleInfo!,
            ),
          ],
          const Divider(height: 18, color: AppColors.border),
          _ProfileInfoRow(
            icon: Icons.lock_clock_outlined,
            label: 'Delivery lockout cutoff',
            value: settings.lockoutDisplay,
          ),
          const Divider(height: 18, color: AppColors.border),
          _ProfileInfoRow(
            icon: Icons.calendar_today_outlined,
            label: 'Joined',
            value: RiderIstTimeUtils.formatDisplayDate(profile.createdAt),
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
    required this.onOpenPendingSync,
    required this.onHelpAndSupport,
    required this.onAboutWorliDairy,
  });

  final VoidCallback onNotificationPreferences;
  final VoidCallback onOpenPendingSync;
  final VoidCallback onHelpAndSupport;
  final VoidCallback onAboutWorliDairy;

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
              value: 'Operations & Support',
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize16,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          _SettingsTile(
            tileKey: const Key('rider_setting_pending_sync'),
            icon: Icons.sync_alt_rounded,
            title: 'Offline Queue & Sync Status',
            onTap: onOpenPendingSync,
          ),
          const Divider(height: 1, color: AppColors.border),
          _SettingsTile(
            tileKey: const Key('rider_setting_notifications'),
            icon: Icons.notifications_outlined,
            title: 'Notification preferences (Device)',
            onTap: onNotificationPreferences,
          ),
          const Divider(height: 1, color: AppColors.border),
          _SettingsTile(
            tileKey: const Key('rider_setting_support'),
            icon: Icons.support_agent_rounded,
            title: 'Hub Operations Info',
            onTap: onHelpAndSupport,
          ),
          const Divider(height: 1, color: AppColors.border),
          _SettingsTile(
            tileKey: const Key('rider_setting_about'),
            icon: Icons.storefront_outlined,
            title: 'About Worli Dairy Rider',
            onTap: onAboutWorliDairy,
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

/// Device notification toggle preferences bottom sheet.
class RiderNotificationPreferencesSheet extends StatelessWidget {
  const RiderNotificationPreferencesSheet({
    super.key,
    required this.routeAlertsEnabled,
    required this.shiftRemindersEnabled,
    required this.onClose,
  });

  final RxBool routeAlertsEnabled;
  final RxBool shiftRemindersEnabled;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Material(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BaseText(
                value: 'Notification Preferences',
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize18,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Obx(
                () => SwitchListTile.adaptive(
                  value: routeAlertsEnabled.value,
                  activeThumbColor: AppColors.primary,
                  title: BaseText(
                    value: 'Route Assignment Alerts',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  onChanged: (v) => routeAlertsEnabled.value = v,
                ),
              ),
              Obx(
                () => SwitchListTile.adaptive(
                  value: shiftRemindersEnabled.value,
                  activeThumbColor: AppColors.primary,
                  title: BaseText(
                    value: '07:00 AM IST Lockout Reminders',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  onChanged: (v) => shiftRemindersEnabled.value = v,
                ),
              ),
              const SizedBox(height: 12),
              AppButton(
                text: 'Done',
                height: 46,
                borderRadius: 12,
                onPressed: onClose,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RiderProfileLoadingPlaceholder extends StatelessWidget {
  const RiderProfileLoadingPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        AppShimmer(height: 102, width: double.infinity, borderRadius: 18),
        SizedBox(height: 14),
        AppShimmer(height: 220, width: double.infinity, borderRadius: 18),
      ],
    );
  }
}
