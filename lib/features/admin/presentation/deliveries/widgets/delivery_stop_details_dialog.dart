import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_delivery_model.dart';
import '../models/admin_delivery_store.dart';
import 'delivery_status_badge.dart';

/// Stop Details dialog supporting sample proof preview & local Demo/Admin status updates.
class DeliveryStopDetailsDialog extends StatefulWidget {
  const DeliveryStopDetailsDialog({
    super.key,
    required this.dateId,
    required this.routeId,
    required this.stopId,
    required this.riderName,
    required this.store,
    required this.onUpdatedMessage,
  });

  final String dateId;
  final String routeId;
  final String stopId;
  final String riderName;
  final AdminDeliveryStore store;
  final ValueChanged<String> onUpdatedMessage;

  @override
  State<DeliveryStopDetailsDialog> createState() =>
      _DeliveryStopDetailsDialogState();
}

class _DeliveryStopDetailsDialogState extends State<DeliveryStopDetailsDialog> {
  AdminNotDeliveredReason? _selectedReason;
  String? _reasonError;

  Future<void> _confirmAndApply({
    required AdminDeliveryStopRecord stop,
    required AdminDeliveryStopStatus nextStatus,
  }) async {
    if (nextStatus == AdminDeliveryStopStatus.delivered &&
        widget.store.simulatePost7AmLockout) {
      setState(() {
        _reasonError =
            'Demo 7:00 AM IST lockout is active. Cannot mark Pending stops as Delivered.';
      });
      return;
    }

    if (nextStatus == AdminDeliveryStopStatus.notDelivered &&
        _selectedReason == null) {
      setState(() {
        _reasonError = 'Please select a reason before marking Not Delivered.';
      });
      return;
    }

    setState(() => _reasonError = null);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('admin_delivery_status_confirm_dialog'),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: BaseText(
          value: 'Confirm Demo/Admin Preview Update',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize18,
            color: AppColors.textPrimary,
          ),
        ),
        content: BaseText(
          value: nextStatus == AdminDeliveryStopStatus.delivered
              ? 'Mark Stop #${stop.stopNumber} (${stop.customer.name}) as Delivered in local Demo/Admin Preview state?'
              : 'Mark Stop #${stop.stopNumber} (${stop.customer.name}) as Not Delivered with reason "${_selectedReason!.label}" in local Demo/Admin Preview state?',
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
            key: const Key('admin_delivery_confirm_apply_button'),
            text: 'Apply Demo Update',
            width: 158,
            height: 40,
            borderRadius: 12,
            backgroundColor: nextStatus.color,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;
    final applied = widget.store.updateStopStatusDemo(
      dateId: widget.dateId,
      routeId: widget.routeId,
      stopId: widget.stopId,
      nextStatus: nextStatus,
      reason: _selectedReason,
    );

    if (!applied) return;
    widget.onUpdatedMessage(
      'Demo/Admin Preview: Stop #${stop.stopNumber} updated to ${nextStatus.label}.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      key: const Key('admin_delivery_stop_details_dialog'),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 720),
        child: ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) {
            final stop = widget.store.findStop(
              widget.dateId,
              widget.routeId,
              widget.stopId,
            );
            if (stop == null) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Stop record not found.'),
              );
            }

            final isPending = stop.status == AdminDeliveryStopStatus.pending;
            final isLockoutActive = widget.store.simulatePost7AmLockout;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: BaseText(
                          value: '#${stop.stopNumber}',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize15,
                            color: AppColors.surface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BaseText(
                              value: stop.customer.name,
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize19,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                BaseText(
                                  value:
                                      '${stop.customer.id} • ${stop.customer.maskedPhone}',
                                  showTranslation: false,
                                  style: mediumTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                DeliveryStatusBadge(status: stop.status),
                              ],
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
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _row('Assigned Rider', widget.riderName),
                        const Divider(height: 16, color: AppColors.border),
                        _row(
                          'Delivery Address',
                          '${stop.customer.address}, ${stop.customer.area}',
                        ),
                        const Divider(height: 16, color: AppColors.border),
                        _row('Ordered Items', stop.itemsSummary),
                        const Divider(height: 16, color: AppColors.border),
                        _row('Instructions', stop.instructions),
                        if (stop.deliveryTimestamp != null) ...[
                          const Divider(height: 16, color: AppColors.border),
                          _row('Sample Timestamp', stop.deliveryTimestamp!),
                        ],
                        if (stop.notDeliveredReason != null) ...[
                          const Divider(height: 16, color: AppColors.border),
                          _row(
                            'Not-Delivered Reason',
                            stop.notDeliveredReason!.label,
                            valueColor: AppColors.notDelivered,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (stop.status == AdminDeliveryStopStatus.delivered) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.delivered.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.delivered.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.photo_camera_back_outlined,
                            color: AppColors.delivered,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                BaseText(
                                  value:
                                      'Proof of Delivery Preview (Placeholder Data)',
                                  showTranslation: false,
                                  style: boldTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.delivered,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                BaseText(
                                  value: stop.proofPlaceholderLabel ??
                                      'Static UI placeholder POD record',
                                  showTranslation: false,
                                  style: regularTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (isPending) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              BaseText(
                                value: 'Demo/Admin Preview Updates',
                                showTranslation: false,
                                style: boldTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: BaseText(
                                  value: 'LOCAL DEMO ONLY',
                                  showTranslation: false,
                                  style: boldTextStyle(
                                    fontSize: fontSize10,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          BaseText(
                            value:
                                'Simulates rider completion inside Admin monitoring. Not a real rider action or wallet charge.',
                            showTranslation: false,
                            style: regularTextStyle(
                              fontSize: fontSize11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          if (isLockoutActive) ...[
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.error.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.error.withValues(alpha: 0.3),
                                ),
                              ),
                              child: BaseText(
                                value:
                                    'Demo 7:00 AM IST cutoff lockout is ON — marking Pending stops Delivered is disabled in UI preview.',
                                showTranslation: false,
                                style: mediumTextStyle(
                                  fontSize: fontSize11,
                                  color: AppColors.error,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          BaseText(
                            value:
                                'Not Delivered Reason (required if marking Not Delivered):',
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: AdminNotDeliveredReason.values.map((r) {
                              final selected = _selectedReason == r;
                              return ChoiceChip(
                                key: Key('admin_delivery_reason_${r.name}'),
                                label: BaseText(
                                  value: r.label,
                                  showTranslation: false,
                                  style: mediumTextStyle(
                                    fontSize: fontSize12,
                                    color: selected
                                        ? AppColors.surface
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                selected: selected,
                                selectedColor: AppColors.notDelivered,
                                backgroundColor: AppColors.surface,
                                side: BorderSide(
                                  color: selected
                                      ? AppColors.notDelivered
                                      : AppColors.border,
                                ),
                                onSelected: (_) {
                                  setState(() {
                                    _selectedReason = r;
                                    _reasonError = null;
                                  });
                                },
                              );
                            }).toList(),
                          ),
                          if (_reasonError != null) ...[
                            const SizedBox(height: 8),
                            BaseText(
                              value: _reasonError!,
                              showTranslation: false,
                              style: mediumTextStyle(
                                fontSize: fontSize12,
                                color: AppColors.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: WrapAlignment.end,
                            children: [
                              OutlinedButton.icon(
                                key: const Key(
                                  'admin_delivery_mark_not_delivered_btn',
                                ),
                                onPressed: () => _confirmAndApply(
                                  stop: stop,
                                  nextStatus:
                                      AdminDeliveryStopStatus.notDelivered,
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.notDelivered,
                                  side: const BorderSide(
                                    color: AppColors.notDelivered,
                                  ),
                                  minimumSize: const Size(0, 42),
                                ),
                                icon: const Icon(
                                  Icons.cancel_outlined,
                                  size: 17,
                                ),
                                label: BaseText(
                                  value: 'Mark Not Delivered (Demo)',
                                  showTranslation: false,
                                  style: semiBoldTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.notDelivered,
                                  ),
                                ),
                              ),
                              AppButton(
                                key: const Key(
                                  'admin_delivery_mark_delivered_btn',
                                ),
                                text: 'Mark Delivered (Demo)',
                                onPressed: isLockoutActive
                                    ? null
                                    : () => _confirmAndApply(
                                        stop: stop,
                                        nextStatus:
                                            AdminDeliveryStopStatus.delivered,
                                      ),
                                height: 42,
                                borderRadius: 12,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _row(
    String label,
    String value, {
    Color valueColor = AppColors.textPrimary,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 136,
          child: BaseText(
            value: label,
            showTranslation: false,
            style: mediumTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: BaseText(
            value: value,
            showTranslation: false,
            style: semiBoldTextStyle(
              fontSize: fontSize12,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
