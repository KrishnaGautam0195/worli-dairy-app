import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_models.dart';
import 'rider_route_widgets.dart';

/// Top delivery summary showing stop #, reactive status, customer, address, and product.
class RiderDeliveryActionSummaryCard extends StatelessWidget {
  const RiderDeliveryActionSummaryCard({super.key, required this.stop});

  final RiderRouteStop stop;

  @override
  Widget build(BuildContext context) {
    final currentStatus = stop.fulfillmentStatus;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: BaseText(
                  value: 'Stop #${stop.sequenceNo}',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.surface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: RiderStopStatusBadge(status: currentStatus),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: BaseText(
              value: stop.paymentStatus.label,
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize11,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          BaseText(
            value: stop.customerName,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize18,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 17,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: BaseText(
                  value: stop.formattedAddress,
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: BaseText(
                    value: stop.productName.isNotEmpty
                        ? stop.productName
                        : 'Dairy Order',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                BaseText(
                  value: stop.quantityAndUnitLabel,
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.primary,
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

/// Visual confirmation card shown after server confirms Delivered.
class RiderDeliverySuccessCard extends StatelessWidget {
  const RiderDeliverySuccessCard({
    super.key,
    required this.recordedTimeDisplay,
    required this.proofSummary,
  });

  final String recordedTimeDisplay;
  final String proofSummary;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.delivered.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.delivered.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.delivered,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Confirmed Delivered by Server',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize15,
                    color: AppColors.delivered,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value: 'Server timestamp: $recordedTimeDisplay',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                BaseText(
                  value: 'Proof: $proofSummary',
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
    );
  }
}

/// Visual card shown when stop is finalized Not Delivered on the server.
class RiderDeliveryNotDeliveredCard extends StatelessWidget {
  const RiderDeliveryNotDeliveredCard({
    super.key,
    required this.reason,
    this.note,
    this.recordedTimeDisplay,
  });

  final String reason;
  final String? note;
  final String? recordedTimeDisplay;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.notDelivered.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.notDelivered.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.cancel_rounded,
            color: AppColors.notDelivered,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Confirmed Not Delivered by Server',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize15,
                    color: AppColors.notDelivered,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value:
                      'Reason: ${RiderFailureReason.formatForDisplay(reason)}',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (note != null && note!.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  BaseText(
                    value: 'Note: $note',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (recordedTimeDisplay != null &&
                    recordedTimeDisplay != '—') ...[
                  const SizedBox(height: 2),
                  BaseText(
                    value: 'Recorded at: $recordedTimeDisplay',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 07:00 IST delivery lockout card rendered when server reports lockout / missed delivery window.
class RiderDeliveryLockoutCard extends StatelessWidget {
  const RiderDeliveryLockoutCard({
    super.key,
    this.serverMessage,
    this.lockoutDisplay = '07:00 AM IST (Asia/Kolkata)',
  });

  final String? serverMessage;
  final String lockoutDisplay;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('delivery_actions_lockout_card'),
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.notDelivered.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.notDelivered, width: 1.3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lock_clock_rounded,
                color: AppColors.notDelivered,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BaseText(
                  value: 'Delivery window closed ($lockoutDisplay)',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize15,
                    color: AppColors.notDelivered,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppColors.notDelivered.withValues(alpha: 0.35),
              ),
            ),
            child: BaseText(
              value: 'Reason: ${RiderFailureReason.missedDeliveryWindowApi}',
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 8),
          BaseText(
            value:
                serverMessage ??
                'Customer is not charged for a missed delivery window.',
            showTranslation: false,
            style: semiBoldTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet requiring a backend-supported Not Delivered reason + optional note.
class RiderNotDeliveredReasonSheet extends StatefulWidget {
  const RiderNotDeliveredReasonSheet({
    super.key,
    required this.onConfirm,
    required this.onCancel,
  });

  final void Function(RiderFailureReason reason, String? note) onConfirm;
  final VoidCallback onCancel;

  @override
  State<RiderNotDeliveredReasonSheet> createState() =>
      _RiderNotDeliveredReasonSheetState();
}

class _RiderNotDeliveredReasonSheetState
    extends State<RiderNotDeliveredReasonSheet> {
  RiderFailureReason? _selectedReason;
  final TextEditingController _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Material(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            18,
            20,
            20 + MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Select Not Delivered Reason',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize18,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value: 'Select one mandatory reason before confirming.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                ...RiderFailureReason.values.map((reason) {
                  final isSelected = _selectedReason == reason;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      key: Key('not_delivered_reason_${reason.name}'),
                      onTap: () => setState(() => _selectedReason = reason),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.notDelivered.withValues(alpha: 0.08)
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.notDelivered
                                : AppColors.border,
                            width: isSelected ? 1.4 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              isSelected
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 20,
                              color: isSelected
                                  ? AppColors.notDelivered
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: BaseText(
                                value: reason.label,
                                showTranslation: false,
                                style: semiBoldTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 6),
                TextField(
                  key: const Key('not_delivered_note_field'),
                  controller: _noteController,
                  maxLines: 2,
                  maxLength: 160,
                  decoration: InputDecoration(
                    labelText: 'Optional note (e.g. gate intercom unreachable)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          key: const Key('not_delivered_cancel_button'),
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
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppButton(
                        key: const Key('not_delivered_confirm_button'),
                        text: 'Continue',
                        height: 46,
                        borderRadius: 12,
                        backgroundColor: AppColors.notDelivered,
                        onPressed: _selectedReason == null
                            ? null
                            : () => widget.onConfirm(
                                _selectedReason!,
                                _noteController.text.trim(),
                              ),
                      ),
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
}
