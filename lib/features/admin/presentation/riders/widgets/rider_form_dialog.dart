import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_rider_route_model.dart';

/// Form payload returned by [RiderFormDialog].
class RiderFormResult {
  const RiderFormResult({
    required this.name,
    required this.phone,
    this.email,
    required this.assignedArea,
    this.address,
    required this.status,
  });

  final String name;
  final String phone;
  final String? email;
  final String assignedArea;
  final String? address;
  final AdminRiderStatus status;
}

/// Modal dialog for adding or editing a delivery rider profile with validation.
class RiderFormDialog extends StatefulWidget {
  const RiderFormDialog({
    super.key,
    this.initialRider,
  });

  final AdminRiderModel? initialRider;

  @override
  State<RiderFormDialog> createState() => _RiderFormDialogState();
}

class _RiderFormDialogState extends State<RiderFormDialog> {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;

  String? _selectedArea;
  late AdminRiderStatus _status;

  bool get _isEditing => widget.initialRider != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialRider;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _phoneController = TextEditingController(text: existing?.phone ?? '');
    _emailController = TextEditingController(text: existing?.email ?? '');
    _addressController = TextEditingController(text: existing?.address ?? '');
    _selectedArea = existing?.assignedArea;
    _status = existing?.status ?? AdminRiderStatus.active;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  String? _validatePhone(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) {
      return 'Phone number is required';
    }
    if (!RegExp(r'^[+0-9\s\-()]+$').hasMatch(text)) {
      return 'Enter a valid phone number';
    }
    final digitsOnly = text.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 10 || digitsOnly.length > 13) {
      return 'Phone number must contain 10 to 13 digits';
    }
    return null;
  }

  String? _validateEmail(String? raw) {
    final text = raw?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!_emailRegex.hasMatch(text)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  void _handleSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop(
      RiderFormResult(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        assignedArea: _selectedArea!,
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        status: _status,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final areaOptions = _selectedArea != null &&
            !kAdminDeliveryAreas.contains(_selectedArea)
        ? [...kAdminDeliveryAreas, _selectedArea!]
        : kAdminDeliveryAreas;

    return Dialog(
      key: const Key('admin_rider_form_dialog'),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BaseText(
                            value: _isEditing ? 'Edit Rider' : 'Add New Rider',
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize20,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          BaseText(
                            value: _isEditing
                                ? 'Update rider profile, delivery area, and active status.'
                                : 'Create a fictional rider record in local Admin state.',
                            showTranslation: false,
                            style: regularTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TextFormField(
                  key: const Key('admin_rider_name_field'),
                  controller: _nameController,
                  style: regularTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textPrimary,
                  ),
                  decoration: _decoration(
                    label: 'Rider Name *',
                    hint: 'e.g., Arjun Mahajan',
                    icon: Icons.person_outline_rounded,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Rider name is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('admin_rider_phone_field'),
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: regularTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textPrimary,
                  ),
                  decoration: _decoration(
                    label: 'Phone Number *',
                    hint: 'e.g., +91 98201 44105',
                    icon: Icons.phone_outlined,
                  ),
                  validator: _validatePhone,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('admin_rider_email_field'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: regularTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textPrimary,
                  ),
                  decoration: _decoration(
                    label: 'Email (Optional)',
                    hint: 'e.g., rider@demo.worlidairy.test',
                    icon: Icons.email_outlined,
                  ),
                  validator: _validateEmail,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  key: const Key('admin_rider_area_field'),
                  initialValue: _selectedArea,
                  isExpanded: true,
                  decoration: _decoration(
                    label: 'Assigned Area *',
                    hint: 'Select delivery area',
                    icon: Icons.location_on_outlined,
                  ),
                  items: areaOptions
                      .map(
                        (area) => DropdownMenuItem<String>(
                          value: area,
                          child: BaseText(
                            value: area,
                            showTranslation: false,
                            style: regularTextStyle(
                              fontSize: fontSize14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _selectedArea = value),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Assigned area is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('admin_rider_address_field'),
                  controller: _addressController,
                  maxLines: 2,
                  style: regularTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textPrimary,
                  ),
                  decoration: _decoration(
                    label: 'Address (Optional)',
                    hint: 'Hub or residential address reference...',
                    icon: Icons.home_outlined,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BaseText(
                              value: 'Rider Status',
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            BaseText(
                              value: _status == AdminRiderStatus.active
                                  ? 'Active — eligible for customer & route assignments.'
                                  : 'Inactive — blocked from new assignments.',
                              showTranslation: false,
                              style: regularTextStyle(
                                fontSize: fontSize11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        key: const Key('admin_rider_form_status_switch'),
                        value: _status == AdminRiderStatus.active,
                        activeThumbColor: AppColors.surface,
                        activeTrackColor: AppColors.primary,
                        onChanged: (isActive) {
                          setState(() {
                            _status = isActive
                                ? AdminRiderStatus.active
                                : AdminRiderStatus.inactive;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.end,
                  children: [
                    OutlinedButton(
                      key: const Key('admin_rider_form_cancel_button'),
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        minimumSize: const Size(110, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: BaseText(
                        value: 'Cancel',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    AppButton(
                      key: const Key('admin_rider_form_save_button'),
                      text: _isEditing ? 'Update Rider' : 'Save Rider',
                      onPressed: _handleSave,
                      height: 44,
                      borderRadius: 12,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, size: 19, color: AppColors.primary),
      labelStyle: regularTextStyle(
        fontSize: fontSize13,
        color: AppColors.textSecondary,
      ),
      hintStyle: regularTextStyle(
        fontSize: fontSize12,
        color: AppColors.textSecondary.withValues(alpha: 0.7),
      ),
      filled: true,
      fillColor: AppColors.background,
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
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    );
  }
}
