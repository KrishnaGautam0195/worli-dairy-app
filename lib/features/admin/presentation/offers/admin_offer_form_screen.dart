import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'models/admin_offer_model.dart';

/// Create or Edit Offer screen inside [AdminLayout] with conditional type rules & validation.
class AdminOfferFormScreen extends StatefulWidget {
  const AdminOfferFormScreen({
    super.key,
    this.initialOffer,
  });

  final AdminOfferModel? initialOffer;

  @override
  State<AdminOfferFormScreen> createState() => _AdminOfferFormScreenState();
}

class _AdminOfferFormScreenState extends State<AdminOfferFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _codeController;
  late final TextEditingController _valueController;
  late final TextEditingController _freeProductController;
  late final TextEditingController _maxPerCustController;
  late final TextEditingController _overallLimitController;
  late final TextEditingController _minAmountController;

  AdminOfferType? _offerType;
  AdminOfferEligibility? _eligibility;
  DateTime? _startDate;
  DateTime? _endDate;
  late AdminOfferStatus _status;
  String? _dateError;

  bool get _isEditing => widget.initialOffer != null;

  bool get _requiresMinAmount =>
      _eligibility == AdminOfferEligibility.minRechargeAmount ||
      _offerType == AdminOfferType.bonusWalletCredit;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialOffer;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    _codeController = TextEditingController(text: existing?.offerCode ?? '');
    _valueController = TextEditingController(
      text: existing != null
          ? (existing.offerValue == existing.offerValue.roundToDouble()
                ? existing.offerValue.toInt().toString()
                : existing.offerValue.toStringAsFixed(2))
          : '',
    );
    _freeProductController = TextEditingController(
      text: existing?.freeProductLabel ?? '',
    );
    _maxPerCustController = TextEditingController(
      text: existing != null ? '${existing.maxUsagePerCustomer}' : '1',
    );
    _overallLimitController = TextEditingController(
      text: existing?.overallUsageLimit?.toString() ?? '',
    );
    _minAmountController = TextEditingController(
      text: existing?.minPurchaseOrRechargeInr != null
          ? (existing!.minPurchaseOrRechargeInr ==
                    existing.minPurchaseOrRechargeInr!.roundToDouble()
                ? existing.minPurchaseOrRechargeInr!.toInt().toString()
                : existing.minPurchaseOrRechargeInr!.toStringAsFixed(2))
          : '',
    );

    _offerType = existing?.offerType;
    _eligibility = existing?.eligibility;
    _startDate = existing?.startDate;
    _endDate = existing?.endDate;
    _status = existing?.status ?? AdminOfferStatus.active;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _codeController.dispose();
    _valueController.dispose();
    _freeProductController.dispose();
    _maxPerCustController.dispose();
    _overallLimitController.dispose();
    _minAmountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart
        ? (_startDate ?? DateTime(2026, 12, 9))
        : (_endDate ?? _startDate ?? DateTime(2026, 12, 20));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2028, 12, 31),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
      _validateDates();
    });
  }

  bool _validateDates() {
    if (_startDate == null || _endDate == null) {
      _dateError = 'Both start date and end date are required.';
      return false;
    }
    final normalizedStart = DateTime(
      _startDate!.year,
      _startDate!.month,
      _startDate!.day,
    );
    final normalizedEnd = DateTime(
      _endDate!.year,
      _endDate!.month,
      _endDate!.day,
    );
    if (normalizedEnd.isBefore(normalizedStart)) {
      _dateError = 'End date must not be earlier than start date.';
      return false;
    }
    _dateError = null;
    return true;
  }

  Future<void> _handleSave() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    final datesValid = _validateDates();
    setState(() {});
    if (!formValid || !datesValid) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('admin_offer_save_confirm_dialog'),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: BaseText(
          value: _isEditing ? 'Confirm Offer Update' : 'Confirm New Offer',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize18,
            color: AppColors.textPrimary,
          ),
        ),
        content: BaseText(
          value: _isEditing
              ? 'Save changes to "${_nameController.text.trim()}" in local Admin state?'
              : 'Create demo offer "${_nameController.text.trim()}" in local Admin state? (Does not publish to Consumer app.)',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize13,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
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
            key: const Key('admin_offer_save_confirm_btn'),
            text: _isEditing ? 'Update Offer' : 'Create Offer',
            width: 138,
            height: 40,
            borderRadius: 12,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    final existing = widget.initialOffer;
    final codeText = _codeController.text.trim().toUpperCase();
    final freeProdText = _freeProductController.text.trim();
    final overallRaw = _overallLimitController.text.trim();
    final minRaw = _minAmountController.text.trim();

    final result = AdminOfferModel(
      id: existing?.id ?? '',
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? 'Configured in Admin Offers demo console.'
          : _descriptionController.text.trim(),
      offerCode: codeText.isEmpty ? null : codeText,
      offerType: _offerType!,
      offerValue: double.parse(_valueController.text.trim()),
      freeProductLabel: _offerType == AdminOfferType.freeProductAddon &&
              freeProdText.isNotEmpty
          ? freeProdText
          : null,
      eligibility: _eligibility!,
      startDate: _startDate!,
      endDate: _endDate!,
      maxUsagePerCustomer: int.parse(_maxPerCustController.text.trim()),
      overallUsageLimit: overallRaw.isEmpty ? null : int.parse(overallRaw),
      minPurchaseOrRechargeInr:
          minRaw.isEmpty ? null : double.parse(minRaw),
      totalCustomersUsed: existing?.totalCustomersUsed ?? 0,
      totalUsageCount: existing?.totalUsageCount ?? 0,
      totalDiscountGivenInr: existing?.totalDiscountGivenInr ?? 0,
      status: _status,
      sampleTrendCounts:
          existing?.sampleTrendCounts ?? const [0, 0, 0, 0, 0, 0],
    );

    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      activeSection: AdminNavSection.offers,
      onSelectSection: (section) {
        if (section == AdminNavSection.offers) {
          Navigator.of(context).pop();
          return;
        }
        Get.toNamed(section.route);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 640;

          return SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 940),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BaseText(
                              value: _isEditing ? 'Edit Offer' : 'Create Offer',
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: isMobile ? fontSize20 : fontSize24,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            BaseText(
                              value:
                                  'Configure offer type, discount/bonus rules, eligibility, schedule dates, and usage limits.',
                              showTranslation: false,
                              style: regularTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          label: BaseText(
                            value: 'Back to Offers',
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize13,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: EdgeInsets.all(isMobile ? 18 : 24),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _sectionHeading('Basic Information'),
                            const SizedBox(height: 12),
                            _buildTwoColRow(
                              isMobile: isMobile,
                              first: TextFormField(
                                key: const Key('admin_offer_name_field'),
                                controller: _nameController,
                                style: regularTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: _decoration(
                                  label: 'Offer Name *',
                                  hint: 'e.g., 10% Active Subscriber Saver',
                                  icon: Icons.local_offer_outlined,
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return 'Offer name is required';
                                  }
                                  return null;
                                },
                              ),
                              second: TextFormField(
                                key: const Key('admin_offer_code_field'),
                                controller: _codeController,
                                textCapitalization:
                                    TextCapitalization.characters,
                                style: regularTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: _decoration(
                                  label: 'Offer Code (Optional)',
                                  hint: 'e.g., MILK10',
                                  icon: Icons.confirmation_number_outlined,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              key: const Key('admin_offer_description_field'),
                              controller: _descriptionController,
                              maxLines: 2,
                              style: regularTextStyle(
                                fontSize: fontSize14,
                                color: AppColors.textPrimary,
                              ),
                              decoration: _decoration(
                                label: 'Offer Description',
                                hint: 'Summary of campaign rules and benefits...',
                                icon: Icons.notes_rounded,
                              ),
                            ),
                            const SizedBox(height: 14),
                            _buildTwoColRow(
                              isMobile: isMobile,
                              first: DropdownButtonFormField<AdminOfferType>(
                                key: const Key('admin_offer_type_field'),
                                initialValue: _offerType,
                                isExpanded: true,
                                decoration: _decoration(
                                  label: 'Offer Type *',
                                  hint: 'Select offer type',
                                  icon: Icons.category_outlined,
                                ),
                                items: AdminOfferType.values
                                    .map(
                                      (type) => DropdownMenuItem<AdminOfferType>(
                                        value: type,
                                        child: BaseText(
                                          value: type.label,
                                          showTranslation: false,
                                          style: regularTextStyle(
                                            fontSize: fontSize13,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) =>
                                    setState(() => _offerType = val),
                                validator: (v) => v == null
                                    ? 'Offer type is required'
                                    : null,
                              ),
                              second: TextFormField(
                                key: const Key('admin_offer_value_field'),
                                controller: _valueController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                style: regularTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: _decoration(
                                  label: _offerType?.valueLabel ??
                                      'Offer Value *',
                                  hint: _offerType?.valueHint ?? 'e.g., 50',
                                  icon: Icons.currency_rupee_rounded,
                                ),
                                validator: (v) {
                                  final raw = v?.trim() ?? '';
                                  if (raw.isEmpty) {
                                    return 'Offer value is required';
                                  }
                                  final parsed = double.tryParse(raw);
                                  if (parsed == null || parsed <= 0) {
                                    return 'Enter a value greater than zero';
                                  }
                                  if (_offerType ==
                                          AdminOfferType.percentageDiscount &&
                                      parsed > 100) {
                                    return 'Percentage cannot exceed 100%';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            if (_offerType ==
                                AdminOfferType.freeProductAddon) ...[
                              const SizedBox(height: 14),
                              TextFormField(
                                key: const Key('admin_offer_free_product_field'),
                                controller: _freeProductController,
                                style: regularTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: _decoration(
                                  label: 'Free Product / Add-on Item *',
                                  hint: 'e.g., Fresh Curd 500 g',
                                  icon: Icons.card_giftcard_rounded,
                                ),
                                validator: (v) {
                                  if (_offerType ==
                                          AdminOfferType.freeProductAddon &&
                                      (v == null || v.trim().isEmpty)) {
                                    return 'Specify the free product or add-on item';
                                  }
                                  return null;
                                },
                              ),
                            ],
                            const SizedBox(height: 14),
                            _buildTwoColRow(
                              isMobile: isMobile,
                              first: _buildDateTile(
                                key: const Key('admin_offer_start_date_btn'),
                                label: 'Start Date *',
                                date: _startDate,
                                onTap: () => _pickDate(isStart: true),
                              ),
                              second: _buildDateTile(
                                key: const Key('admin_offer_end_date_btn'),
                                label: 'End Date *',
                                date: _endDate,
                                onTap: () => _pickDate(isStart: false),
                              ),
                            ),
                            if (_dateError != null) ...[
                              const SizedBox(height: 6),
                              BaseText(
                                value: _dateError!,
                                showTranslation: false,
                                style: mediumTextStyle(
                                  fontSize: fontSize12,
                                  color: AppColors.error,
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            DropdownButtonFormField<AdminOfferStatus>(
                              key: const Key('admin_offer_status_field'),
                              initialValue: _status,
                              isExpanded: true,
                              decoration: _decoration(
                                label: 'Offer Status (Demo State)',
                                hint: 'Select status',
                                icon: Icons.toggle_on_outlined,
                              ),
                              items: AdminOfferStatus.values
                                  .map(
                                    (s) => DropdownMenuItem<AdminOfferStatus>(
                                      value: s,
                                      child: BaseText(
                                        value: s.label,
                                        showTranslation: false,
                                        style: regularTextStyle(
                                          fontSize: fontSize14,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) {
                                if (val != null) setState(() => _status = val);
                              },
                            ),
                            const SizedBox(height: 22),
                            _sectionHeading('Eligibility & Usage Rules'),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<AdminOfferEligibility>(
                              key: const Key('admin_offer_eligibility_field'),
                              initialValue: _eligibility,
                              isExpanded: true,
                              decoration: _decoration(
                                label: 'Customer Eligibility *',
                                hint: 'Select eligible audience',
                                icon: Icons.group_outlined,
                              ),
                              items: AdminOfferEligibility.values
                                  .map(
                                    (e) =>
                                        DropdownMenuItem<AdminOfferEligibility>(
                                          value: e,
                                          child: BaseText(
                                            value: e.label,
                                            showTranslation: false,
                                            style: regularTextStyle(
                                              fontSize: fontSize13,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ),
                                  )
                                  .toList(),
                              onChanged: (val) =>
                                  setState(() => _eligibility = val),
                              validator: (v) => v == null
                                  ? 'Eligibility condition is required'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                            _buildTwoColRow(
                              isMobile: isMobile,
                              first: TextFormField(
                                key: const Key('admin_offer_max_per_cust_field'),
                                controller: _maxPerCustController,
                                keyboardType: TextInputType.number,
                                style: regularTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: _decoration(
                                  label: 'Max Usage Per Customer *',
                                  hint: 'e.g., 1',
                                  icon: Icons.person_outline_rounded,
                                ),
                                validator: (v) {
                                  final parsed = int.tryParse(v?.trim() ?? '');
                                  if (parsed == null || parsed <= 0) {
                                    return 'Enter a positive integer limit';
                                  }
                                  return null;
                                },
                              ),
                              second: TextFormField(
                                key: const Key('admin_offer_overall_limit_field'),
                                controller: _overallLimitController,
                                keyboardType: TextInputType.number,
                                style: regularTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                                decoration: _decoration(
                                  label: 'Overall Usage Limit (Optional)',
                                  hint: 'e.g., 500',
                                  icon: Icons.groups_outlined,
                                ),
                                validator: (v) {
                                  final raw = v?.trim() ?? '';
                                  if (raw.isEmpty) return null;
                                  final parsed = int.tryParse(raw);
                                  if (parsed == null || parsed <= 0) {
                                    return 'Enter a positive integer or leave blank';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              key: const Key('admin_offer_min_amount_field'),
                              controller: _minAmountController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              style: regularTextStyle(
                                fontSize: fontSize14,
                                color: AppColors.textPrimary,
                              ),
                              decoration: _decoration(
                                label: _requiresMinAmount
                                    ? 'Minimum Recharge / Purchase (INR) *'
                                    : 'Minimum Purchase / Recharge (Optional)',
                                hint: 'e.g., 2000',
                                icon: Icons.account_balance_wallet_outlined,
                              ),
                              validator: (v) {
                                final raw = v?.trim() ?? '';
                                if (raw.isEmpty) {
                                  return _requiresMinAmount
                                      ? 'Minimum amount is required for this offer/eligibility'
                                      : null;
                                }
                                final parsed = double.tryParse(raw);
                                if (parsed == null || parsed <= 0) {
                                  return 'Enter a valid positive INR amount';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),
                            const Divider(height: 1, color: AppColors.border),
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              alignment: WrapAlignment.end,
                              children: [
                                OutlinedButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.textPrimary,
                                    side: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                    minimumSize: const Size(110, 46),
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
                                AppButton(
                                  key: const Key('admin_offer_form_save_btn'),
                                  text: _isEditing
                                      ? 'Update Offer'
                                      : 'Save Offer',
                                  onPressed: _handleSave,
                                  height: 46,
                                  borderRadius: 12,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 22,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionHeading(String title) {
    return BaseText(
      value: title,
      showTranslation: false,
      style: boldTextStyle(fontSize: fontSize16, color: AppColors.primary),
    );
  }

  Widget _buildTwoColRow({
    required bool isMobile,
    required Widget first,
    required Widget second,
  }) {
    if (isMobile) {
      return Column(
        children: [
          first,
          const SizedBox(height: 14),
          second,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 14),
        Expanded(child: second),
      ],
    );
  }

  Widget _buildDateTile({
    required Key key,
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: _decoration(
          label: label,
          hint: 'Select date',
          icon: Icons.calendar_today_rounded,
        ),
        child: BaseText(
          value: date != null ? formatOfferDate(date) : 'Tap to choose date',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize14,
            color: date != null
                ? AppColors.textPrimary
                : AppColors.textSecondary,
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
