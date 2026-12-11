import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_models.dart';
import 'rider_route_widgets.dart';

/// Customer overview card showing stop #, fulfillment status, separate payment status,
/// customer name, optional phone call trigger, and address.
class RiderStopCustomerCard extends StatelessWidget {
  const RiderStopCustomerCard({
    super.key,
    required this.stop,
    this.onCallCustomer,
  });

  final RiderRouteStop stop;
  final VoidCallback? onCallCustomer;

  @override
  Widget build(BuildContext context) {
    final status = stop.fulfillmentStatus;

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
              const SizedBox(width: 10),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: RiderStopStatusBadge(status: status),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          BaseText(
            value: stop.customerName,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize18,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.phone_outlined,
                size: 17,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BaseText(
                  value: stop.customerPhone ?? 'Phone number not shared',
                  showTranslation: false,
                  style: mediumTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (stop.customerPhone != null && onCallCustomer != null)
                TextButton.icon(
                  key: const Key('stop_details_call_button'),
                  onPressed: onCallCustomer,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  icon: const Icon(Icons.call_outlined, size: 16),
                  label: Text(
                    'Call',
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: 'Delivery Address',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      BaseText(
                        value: stop.formattedAddress,
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                      ),
                    ],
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

/// High-contrast delivery instructions banner with fallback when absent.
class RiderStopInstructionsCard extends StatelessWidget {
  const RiderStopInstructionsCard({super.key, required this.instruction});

  final String? instruction;

  @override
  Widget build(BuildContext context) {
    final hasInstruction =
        instruction != null && instruction!.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: hasInstruction
            ? AppColors.accent.withValues(alpha: 0.25)
            : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasInstruction ? AppColors.accent : AppColors.border,
          width: 1.3,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: hasInstruction ? AppColors.accent : AppColors.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              hasInstruction
                  ? Icons.campaign_rounded
                  : Icons.speaker_notes_off_outlined,
              size: 20,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Delivery Instructions',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value: hasInstruction
                      ? instruction!
                      : 'No special instructions',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize15,
                    color: hasInstruction
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    height: 1.35,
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

/// Ordered dairy product breakdown card for the stop.
class RiderStopProductsCard extends StatelessWidget {
  const RiderStopProductsCard({super.key, required this.stop});

  final RiderRouteStop stop;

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
            value: 'Ordered Product',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.local_drink_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: stop.productName.isNotEmpty
                            ? stop.productName
                            : 'Dairy Order',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      BaseText(
                        value:
                            '${stop.productUnit.isNotEmpty ? stop.productUnit : 'Unit'} • Source: ${stop.orderSource}',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.32),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: BaseText(
                    value: stop.quantityAndUnitLabel,
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textPrimary,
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
}

/// Backend delivery status, separate payment info, timestamps, and proof metadata card.
class RiderStopDeliveryInfoCard extends StatelessWidget {
  const RiderStopDeliveryInfoCard({
    super.key,
    required this.stop,
    required this.lockoutDisplay,
  });

  final RiderRouteStop stop;
  final String lockoutDisplay;

  @override
  Widget build(BuildContext context) {
    final rec = stop.deliveryRecord;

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
            value: 'Delivery & Order Metadata',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _InfoSummaryRow(
            label: 'Scheduled delivery date',
            value: RiderIstTimeUtils.formatDisplayDate(stop.deliveryDate),
          ),
          const Divider(height: 16, color: AppColors.border),
          _InfoSummaryRow(
            label: 'Server delivery lockout',
            value: lockoutDisplay,
          ),
          const Divider(height: 16, color: AppColors.border),
          _InfoSummaryRow(
            label: 'Fulfillment status',
            value: stop.fulfillmentStatus.label,
            highlightValue: true,
          ),
          const Divider(height: 16, color: AppColors.border),
          _InfoSummaryRow(
            label: 'Order payment status (separate)',
            value: stop.paymentStatus.label,
          ),
          if (stop.paymentStatus == RiderOrderPaymentStatus.pending) ...[
            const SizedBox(height: 6),
            BaseText(
              value: 'Orders with Payment Pending remain eligible for delivery. Do not collect cash or debit Consumer wallets during delivery.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.textSecondary,
                height: 1.35,
              ),
            ),
          ],
          if (rec != null) ...[
            const Divider(height: 16, color: AppColors.border),
            _InfoSummaryRow(
              label: 'Server recorded at',
              value: rec.recordedTimeDisplay,
            ),
            if (rec.failureReason != null &&
                rec.failureReason!.trim().isNotEmpty) ...[
              const Divider(height: 16, color: AppColors.border),
              _InfoSummaryRow(
                label: 'Reason',
                value: RiderFailureReason.formatForDisplay(rec.failureReason),
              ),
            ],
            if (rec.hasAnyProof) ...[
              const Divider(height: 16, color: AppColors.border),
              _InfoSummaryRow(
                label: 'Proof recorded',
                value: rec.hasPhotoProof && rec.hasGpsProof
                    ? 'Photo & GPS'
                    : (rec.hasPhotoProof
                          ? 'Delivery Photo'
                          : 'GPS & Timestamp'),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _InfoSummaryRow extends StatelessWidget {
  const _InfoSummaryRow({
    required this.label,
    required this.value,
    this.highlightValue = false,
  });

  final String label;
  final String value;
  final bool highlightValue;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: BaseText(
            value: label,
            showTranslation: false,
            style: mediumTextStyle(
              fontSize: fontSize13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: BaseText(
            value: value,
            showTranslation: false,
            textAlign: TextAlign.end,
            style: boldTextStyle(
              fontSize: fontSize13,
              color: highlightValue ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
