import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'models/admin_settings_model.dart';

/// Admin Module 8 — Settings screen for operational cutoffs, lockout, delivery window & IST timezone.
///
/// NOTE: Static UI phase implementation only. Local state updates do NOT enforce
/// cutoff or lockout behavior across Consumer and Rider apps. Future backend integration
/// must enforce these timings centrally using `Asia/Kolkata` (IST).
class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  AdminSettingsModel _savedSettings = const AdminSettingsModel();
  late TimeOfDay _draftOrderCutoff = _savedSettings.nextDayOrderCutoff;
  late TimeOfDay _draftRiderLockout = _savedSettings.riderDeliveryLockout;

  bool get _hasUnsavedChanges =>
      _draftOrderCutoff != _savedSettings.nextDayOrderCutoff ||
      _draftRiderLockout != _savedSettings.riderDeliveryLockout;

  List<String> get _validationErrors => AdminSettingsModel.validateTimes(
    orderCutoff: _draftOrderCutoff,
    riderLockout: _draftRiderLockout,
    deliveryWindowStart: _savedSettings.deliveryWindowStart,
  );

  void _showFeedback(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.error : AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _pickOrderCutoff() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _draftOrderCutoff,
      helpText: 'Select Next-Day Order Cutoff (IST)',
    );
    if (picked == null) return;
    setState(() => _draftOrderCutoff = picked);
  }

  Future<void> _pickRiderLockout() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _draftRiderLockout,
      helpText: 'Select Rider Delivery Lockout (IST)',
    );
    if (picked == null) return;
    setState(() => _draftRiderLockout = picked);
  }

  Future<void> _handleSaveSettings() async {
    final errors = _validationErrors;
    if (errors.isNotEmpty) {
      _showFeedback(errors.first, isError: true);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('admin_settings_save_confirm_dialog'),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: BaseText(
          value: 'Confirm Settings Update',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize18,
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BaseText(
              value:
                  'Apply these operational times in local Admin UI state?\n\n'
                  '• Next-Day Order Cutoff: ${formatTimeOfDayIst(_draftOrderCutoff)}\n'
                  '• Rider Delivery Lockout: ${formatTimeOfDayIst(_draftRiderLockout)}\n'
                  '• Delivery Window: ${_savedSettings.formattedDeliveryWindowRange}\n'
                  '• Timezone: ${_savedSettings.timezoneId} (${_savedSettings.timezoneAbbreviation})',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            BaseText(
              value:
                  'Note: Local UI demonstration only. Centralized backend enforcement is required to apply rules across Consumer and Rider apps.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize11,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            key: const Key('admin_settings_save_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: BaseText(
              value: 'Cancel',
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          AppButton(
            key: const Key('admin_settings_save_confirm_button'),
            text: 'Save Settings',
            width: 138,
            height: 40,
            borderRadius: 12,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;
    setState(() {
      _savedSettings = _savedSettings.copyWith(
        nextDayOrderCutoff: _draftOrderCutoff,
        riderDeliveryLockout: _draftRiderLockout,
      );
    });
    _showFeedback(
      'Settings saved locally: Cutoff ${_savedSettings.formattedOrderCutoff}, Lockout ${_savedSettings.formattedRiderLockout}.',
    );
  }

  void _handleResetToDefault() {
    setState(() {
      _savedSettings = const AdminSettingsModel();
      _draftOrderCutoff = AdminSettingsModel.defaultOrderCutoff;
      _draftRiderLockout = AdminSettingsModel.defaultRiderLockout;
    });
    _showFeedback(
      'Restored defaults: 8:00 PM IST order cutoff, 7:00 AM IST rider lockout, 5:00–7:00 AM IST delivery window.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final errors = _validationErrors;

    return AdminLayout(
      activeSection: AdminNavSection.settings,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isDesktop = width >= 920;
          final isMobile = width < 640;

          return SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1220),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(isMobile: isMobile),
                    const SizedBox(height: 16),
                    _buildConfiguredSummarySection(isMobile: isMobile),
                    if (errors.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _buildValidationBanner(errors),
                    ],
                    const SizedBox(height: 16),
                    if (isDesktop) ...[
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: _buildOrderDemandSection()),
                            const SizedBox(width: 16),
                            Expanded(child: _buildRiderOperationsSection()),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: _buildDeliveryWindowSection()),
                            const SizedBox(width: 16),
                            Expanded(child: _buildTimezoneSection()),
                          ],
                        ),
                      ),
                    ] else ...[
                      _buildOrderDemandSection(),
                      const SizedBox(height: 16),
                      _buildRiderOperationsSection(),
                      const SizedBox(height: 16),
                      _buildDeliveryWindowSection(),
                      const SizedBox(height: 16),
                      _buildTimezoneSection(),
                    ],
                    const SizedBox(height: 18),
                    _buildActionsBar(hasValidationErrors: errors.isNotEmpty),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader({required bool isMobile}) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Settings',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: isMobile ? fontSize20 : fontSize24,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value:
                      'Configure daily order cutoff, rider delivery lockout, morning delivery window, and fixed IST timezone policy.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _hasUnsavedChanges
                  ? AppColors.accent.withValues(alpha: 0.4)
                  : AppColors.background,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
            ),
            child: BaseText(
              value: _hasUnsavedChanges
                  ? 'Unsaved Local Changes'
                  : 'Static UI State (${_savedSettings.timezoneAbbreviation})',
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize11,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfiguredSummarySection({required bool isMobile}) {
    return Container(
      key: const Key('admin_settings_summary_card'),
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              BaseText(
                value: 'Currently Configured Settings Summary',
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize17,
                  color: AppColors.textPrimary,
                ),
              ),
              BaseText(
                value: 'Local UI State — Not Backend Enforced',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < 540
                  ? 1
                  : (constraints.maxWidth >= 900 ? 4 : 2);
              const spacing = 12.0;
              final itemWidth = columns == 1
                  ? constraints.maxWidth
                  : (constraints.maxWidth - (spacing * (columns - 1))) /
                        columns;

              final items = [
                _SummaryItem(
                  label: 'Next-Day Order Cutoff',
                  value: _savedSettings.formattedOrderCutoff,
                  icon: Icons.event_repeat_rounded,
                  color: AppColors.primary,
                ),
                _SummaryItem(
                  label: 'Rider Delivery Lockout',
                  value: _savedSettings.formattedRiderLockout,
                  icon: Icons.lock_clock_rounded,
                  color: AppColors.error,
                ),
                _SummaryItem(
                  label: 'Delivery Window',
                  value: _savedSettings.formattedDeliveryWindowRange,
                  icon: Icons.local_shipping_outlined,
                  color: AppColors.delivered,
                ),
                _SummaryItem(
                  label: 'Timezone Policy',
                  value:
                      '${_savedSettings.timezoneId} (${_savedSettings.timezoneAbbreviation})',
                  icon: Icons.public_rounded,
                  color: AppColors.info,
                ),
              ];

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: items
                    .map((item) => SizedBox(width: itemWidth, child: item))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildValidationBanner(List<String> errors) {
    return Container(
      key: const Key('admin_settings_validation_banner'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 20,
            color: AppColors.error,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Invalid Time Configuration',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(height: 4),
                ...errors.map(
                  (msg) => Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: BaseText(
                      value: '• $msg',
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.error,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderDemandSection() {
    return _SectionCard(
      badge: 'A',
      title: 'Order & Demand Settings',
      icon: Icons.assignment_outlined,
      accentColor: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: 'Next-Day Order Cutoff',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize14,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          BaseText(
            value:
                'Orders or subscription changes submitted after the cutoff apply to the following eligible delivery day.',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          _TimePickerTile(
            buttonKey: const Key('admin_settings_order_cutoff_picker'),
            label: 'Selected Cutoff Time',
            timeLabel: formatTimeOfDayIst(_draftOrderCutoff),
            defaultNote: 'Default: 8:00 PM IST',
            onPick: _pickOrderCutoff,
          ),
        ],
      ),
    );
  }

  Widget _buildRiderOperationsSection() {
    return _SectionCard(
      badge: 'B',
      title: 'Rider Operations Settings',
      icon: Icons.delivery_dining_outlined,
      accentColor: AppColors.error,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: 'Rider Delivery Lockout',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize14,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          BaseText(
            value:
                'Riders cannot mark deliveries as Delivered after the lockout time.',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          _TimePickerTile(
            buttonKey: const Key('admin_settings_rider_lockout_picker'),
            label: 'Selected Lockout Time',
            timeLabel: formatTimeOfDayIst(_draftRiderLockout),
            defaultNote: 'Default: 7:00 AM IST',
            onPick: _pickRiderLockout,
          ),
        ],
      ),
    );
  }

  Widget _buildDeliveryWindowSection() {
    return _SectionCard(
      badge: 'C',
      title: 'Delivery Window',
      icon: Icons.wb_twilight_rounded,
      accentColor: AppColors.delivered,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: 'Expected Daily Delivery Window',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize14,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          BaseText(
            value:
                'Defines the expected morning window for doorstep customer deliveries. This window is distinct from the Rider Delivery Lockout rule.',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ReadOnlyInfoTile(
                  label: 'Window Start',
                  value: _savedSettings.formattedDeliveryWindowStart,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ReadOnlyInfoTile(
                  label: 'Window End',
                  value: _savedSettings.formattedDeliveryWindowEnd,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimezoneSection() {
    return _SectionCard(
      badge: 'D',
      title: 'Timezone Information',
      icon: Icons.schedule_rounded,
      accentColor: AppColors.info,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: 'Fixed Business Timezone',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize14,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          BaseText(
            value:
                'All business cutoff and lockout times must follow IST regardless of a user\'s device timezone. Future backend services must evaluate these rules centrally in Asia/Kolkata.',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _ReadOnlyInfoTile(
                  label: 'Timezone',
                  value: _savedSettings.timezoneId,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ReadOnlyInfoTile(
                  label: 'Abbreviation',
                  value: _savedSettings.timezoneAbbreviation,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionsBar({required bool hasValidationErrors}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: BaseText(
              value:
                  'Static UI phase: Saving updates local Admin UI state only and does not enforce rules across Consumer or Rider mobile apps.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                key: const Key('admin_settings_reset_default_button'),
                onPressed: _handleResetToDefault,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.border),
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.restore_rounded, size: 18),
                label: BaseText(
                  value: 'Reset to Default',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              AppButton(
                key: const Key('admin_settings_save_button'),
                text: 'Save Settings',
                leadingIcon: const Icon(
                  Icons.save_outlined,
                  size: 18,
                  color: AppColors.surface,
                ),
                onPressed: hasValidationErrors ? null : _handleSaveSettings,
                height: 44,
                borderRadius: 12,
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: label,
                  showTranslation: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: regularTextStyle(
                    fontSize: fontSize11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                BaseText(
                  value: value,
                  showTranslation: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: boldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textPrimary,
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.badge,
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.child,
  });

  final String badge;
  final String title;
  final IconData icon;
  final Color accentColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 17, color: accentColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BaseText(
                  value: '$badge. $title',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize16,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _TimePickerTile extends StatelessWidget {
  const _TimePickerTile({
    required this.buttonKey,
    required this.label,
    required this.timeLabel,
    required this.defaultNote,
    required this.onPick,
  });

  final Key buttonKey;
  final String label;
  final String timeLabel;
  final String defaultNote;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BaseText(
                value: label,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize11,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              BaseText(
                value: timeLabel,
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              BaseText(
                value: defaultNote,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          OutlinedButton.icon(
            key: buttonKey,
            onPressed: onPick,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.access_time_rounded, size: 17),
            label: BaseText(
              value: 'Select Time',
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadOnlyInfoTile extends StatelessWidget {
  const _ReadOnlyInfoTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: label,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize15,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
