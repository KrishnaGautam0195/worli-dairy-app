import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/rider_stop_details_presentation_data.dart';
import 'rider_route_widgets.dart';

/// Customer overview card showing stop number, status, name, phone, and address.
class RiderStopCustomerCard extends StatelessWidget {
  const RiderStopCustomerCard({
    super.key,
    required this.details,
  });

  final RiderStopDetailsPresentationData details;

  @override
  Widget build(BuildContext context) {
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
                  value: 'Stop #${details.stopNumber}',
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
                  child: RiderStopStatusBadge(status: details.status),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          BaseText(
            value: details.customerName,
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
                  value: details.phonePlaceholder,
                  showTranslation: false,
                  style: mediumTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textSecondary,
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
                        value: details.deliveryAddress,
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
  const RiderStopInstructionsCard({
    super.key,
    required this.instruction,
  });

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
              color: hasInstruction
                  ? AppColors.accent
                  : AppColors.background,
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

/// Ordered dairy products breakdown card for the stop.
class RiderStopProductsCard extends StatelessWidget {
  const RiderStopProductsCard({
    super.key,
    required this.products,
  });

  final List<RiderStopOrderProductItem> products;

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
            value: 'Ordered Products',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (products.isEmpty)
            BaseText(
              value: 'No ordered product items available.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize14,
                color: AppColors.textSecondary,
              ),
            )
          else
            ...products.map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 10),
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
                            value: item.productName,
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          BaseText(
                            value:
                                '${item.variant} • Qty: ${item.requiredQuantity}',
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
                        value: item.totalUnitsLabel,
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
            ),
        ],
      ),
    );
  }
}

/// Compact summary of scheduled delivery date, time window, total qty, and notes.
class RiderStopDeliveryInfoCard extends StatelessWidget {
  const RiderStopDeliveryInfoCard({
    super.key,
    required this.details,
  });

  final RiderStopDetailsPresentationData details;

  @override
  Widget build(BuildContext context) {
    final notes =
        (details.additionalNotes != null &&
            details.additionalNotes!.trim().isNotEmpty)
        ? details.additionalNotes!
        : 'No additional notes';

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
            value: 'Delivery Information',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          _InfoSummaryRow(
            label: 'Scheduled delivery date',
            value: details.scheduledDate,
          ),
          const Divider(height: 16, color: AppColors.border),
          _InfoSummaryRow(
            label: 'Delivery time window',
            value: details.deliveryTimeWindow,
          ),
          const Divider(height: 16, color: AppColors.border),
          _InfoSummaryRow(
            label: 'Total product quantity',
            value: details.totalProductQuantity,
            highlightValue: true,
          ),
          const Divider(height: 16, color: AppColors.border),
          BaseText(
            value: 'Additional delivery notes',
            showTranslation: false,
            style: mediumTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: notes,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize14,
              color: AppColors.textPrimary,
              height: 1.35,
            ),
          ),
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
        BaseText(
          value: value,
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize14,
            color: highlightValue ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
