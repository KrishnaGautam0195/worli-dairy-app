import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_customer_model.dart';

/// Result returned when an Admin confirms a manual local wallet adjustment.
class WalletAdjustmentSubmission {
  const WalletAdjustmentSubmission({
    required this.type,
    required this.amountInr,
    required this.reason,
    this.referenceNote,
  });

  final AdminWalletAdjustmentType type;
  final double amountInr;
  final String reason;
  final String? referenceNote;
}

/// Modal dialog wrapper around [WalletAdjustmentFormBody].
class WalletAdjustmentDialog extends StatelessWidget {
  const WalletAdjustmentDialog({
    super.key,
    required this.customer,
  });

  final AdminCustomerModel customer;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      key: const Key('admin_wallet_adjustment_dialog'),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: WalletAdjustmentFormBody(
            customer: customer,
            onCancel: () => Navigator.of(context).pop(),
            onSubmitConfirmed: (submission) =>
                Navigator.of(context).pop(submission),
          ),
        ),
      ),
    );
  }
}

/// Shared validated form body used by both [WalletAdjustmentDialog] and [AdminWalletAdjustmentScreen].
class WalletAdjustmentFormBody extends StatefulWidget {
  const WalletAdjustmentFormBody({
    super.key,
    required this.customer,
    required this.onCancel,
    required this.onSubmitConfirmed,
  });

  final AdminCustomerModel customer;
  final VoidCallback onCancel;
  final ValueChanged<WalletAdjustmentSubmission> onSubmitConfirmed;

  @override
  State<WalletAdjustmentFormBody> createState() =>
      _WalletAdjustmentFormBodyState();
}

class _WalletAdjustmentFormBodyState extends State<WalletAdjustmentFormBody> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();

  AdminWalletAdjustmentType? _selectedType;
  String? _typeError;

  @override
  void dispose() {
    _amountController.dispose();
    _reasonController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  double? get _parsedAmount {
    final parsed = double.tryParse(_amountController.text.trim());
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  double? get _projectedBalance {
    final amount = _parsedAmount;
    if (amount == null || _selectedType == null) return null;
    return _selectedType == AdminWalletAdjustmentType.credit
        ? widget.customer.walletBalanceInr + amount
        : widget.customer.walletBalanceInr - amount;
  }

  Future<void> _handleConfirmTap() async {
    final isFieldsValid = _formKey.currentState?.validate() ?? false;
    final missingType = _selectedType == null;

    setState(() {
      _typeError = missingType
          ? 'Please select Credit or Debit adjustment type.'
          : null;
    });

    if (missingType || !isFieldsValid) return;

    final type = _selectedType!;
    final amount = double.parse(_amountController.text.trim());
    final reason = _reasonController.text.trim();
    final reference = _referenceController.text.trim();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('admin_wallet_adjustment_confirm_dialog'),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: BaseText(
          value: 'Confirm Demo Wallet ${type.label}',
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
                  'Apply a local UI ${type.label.toLowerCase()} of ${formatAdminInr(amount)} to ${widget.customer.name} (${widget.customer.id})?',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textPrimary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            BaseText(
              value: 'Reason: $reason',
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: AppColors.textSecondary,
              ),
            ),
            if (reference.isNotEmpty) ...[
              const SizedBox(height: 4),
              BaseText(
                value: 'Reference: $reference',
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: 10),
            BaseText(
              value:
                  'Note: Demo / local UI adjustment only. No real money movement or backend processing occurs.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            key: const Key('admin_wallet_confirm_cancel_button'),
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
            key: const Key('admin_wallet_confirm_apply_button'),
            text: 'Confirm ${type.label}',
            width: 140,
            height: 40,
            borderRadius: 12,
            backgroundColor: type == AdminWalletAdjustmentType.credit
                ? AppColors.primary
                : AppColors.error,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;
    widget.onSubmitConfirmed(
      WalletAdjustmentSubmission(
        type: type,
        amountInr: amount,
        reason: reason,
        referenceNote: reference.isEmpty ? null : reference,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final projected = _projectedBalance;

    return Form(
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
                      value: 'Manual Wallet Adjustment',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize20,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    BaseText(
                      value: 'Local UI Demo — No real financial transaction',
                      showTranslation: false,
                      style: mediumTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: BaseText(
                  value: 'DEMO ONLY',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize10,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: widget.customer.name,
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      BaseText(
                        value:
                            '${widget.customer.id} • ${widget.customer.area}',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    BaseText(
                      value: 'Current Balance',
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    BaseText(
                      value: widget.customer.formattedBalance,
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize16,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          BaseText(
            value: 'Adjustment Type *',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: AdminWalletAdjustmentType.values.map((type) {
              final selected = _selectedType == type;
              final isCredit = type == AdminWalletAdjustmentType.credit;
              final activeColor =
                  isCredit ? AppColors.primary : AppColors.error;

              return ChoiceChip(
                key: Key('admin_wallet_type_${type.name}'),
                avatar: Icon(
                  isCredit
                      ? Icons.add_circle_outline_rounded
                      : Icons.remove_circle_outline_rounded,
                  size: 18,
                  color: selected ? AppColors.surface : activeColor,
                ),
                label: BaseText(
                  value: type.label,
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: selected ? AppColors.surface : AppColors.textPrimary,
                  ),
                ),
                selected: selected,
                selectedColor: activeColor,
                backgroundColor: AppColors.background,
                side: BorderSide(
                  color: selected ? activeColor : AppColors.border,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedType = type;
                    _typeError = null;
                  });
                },
              );
            }).toList(),
          ),
          if (_typeError != null) ...[
            const SizedBox(height: 6),
            BaseText(
              value: _typeError!,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.error,
              ),
            ),
          ],
          const SizedBox(height: 16),
          TextFormField(
            key: const Key('admin_wallet_amount_field'),
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            style: regularTextStyle(
              fontSize: fontSize14,
              color: AppColors.textPrimary,
            ),
            decoration: _inputDecoration(
              label: 'Amount (INR) *',
              hint: 'e.g., 150',
              icon: Icons.currency_rupee_rounded,
            ),
            validator: (value) {
              final raw = value?.trim() ?? '';
              if (raw.isEmpty) return 'Amount is required';
              final parsed = double.tryParse(raw);
              if (parsed == null || parsed <= 0) {
                return 'Enter a valid positive amount';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const Key('admin_wallet_reason_field'),
            controller: _reasonController,
            maxLines: 2,
            style: regularTextStyle(
              fontSize: fontSize14,
              color: AppColors.textPrimary,
            ),
            decoration: _inputDecoration(
              label: 'Mandatory Reason *',
              hint: 'e.g., Damaged packet courtesy credit or duplicate deduction reversal',
              icon: Icons.edit_note_rounded,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Reason is mandatory for wallet adjustments';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const Key('admin_wallet_reference_field'),
            controller: _referenceController,
            style: regularTextStyle(
              fontSize: fontSize14,
              color: AppColors.textPrimary,
            ),
            decoration: _inputDecoration(
              label: 'Reference / Note (Optional)',
              hint: 'e.g., Ticket #SUP-409',
              icon: Icons.tag_rounded,
            ),
          ),
          if (projected != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  BaseText(
                    value: 'Projected Dummy Balance:',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  BaseText(
                    value: formatAdminInr(projected),
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize14,
                      color: projected < 0
                          ? AppColors.error
                          : AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.end,
            children: [
              OutlinedButton(
                key: const Key('admin_wallet_form_cancel_button'),
                onPressed: widget.onCancel,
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
                key: const Key('admin_wallet_form_submit_button'),
                text: 'Confirm Adjustment',
                onPressed: _handleConfirmTap,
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

  InputDecoration _inputDecoration({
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
