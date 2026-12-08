import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_offer_model.dart';
import 'offer_status_badge.dart';

/// Responsive desktop table and mobile/tablet card list for Admin Offers.
class OfferTable extends StatelessWidget {
  const OfferTable({
    super.key,
    required this.offers,
    required this.isDesktop,
    required this.onViewDetails,
    required this.onEditOffer,
    required this.onToggleOffer,
  });

  final List<AdminOfferModel> offers;
  final bool isDesktop;
  final ValueChanged<AdminOfferModel> onViewDetails;
  final ValueChanged<AdminOfferModel> onEditOffer;
  final ValueChanged<AdminOfferModel> onToggleOffer;

  @override
  Widget build(BuildContext context) {
    if (!isDesktop) {
      return Column(
        children: offers
            .map(
              (offer) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _MobileOfferCard(
                  offer: offer,
                  onView: () => onViewDetails(offer),
                  onEdit: () => onEditOffer(offer),
                  onToggle: () => onToggleOffer(offer),
                ),
              ),
            )
            .toList(),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tableWidth = constraints.maxWidth < 1180
              ? 1180.0
              : constraints.maxWidth;

          return ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: tableWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: AppColors.background,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 100, child: _header('Offer ID')),
                          Expanded(flex: 3, child: _header('Offer Name')),
                          Expanded(flex: 2, child: _header('Offer Type')),
                          Expanded(flex: 2, child: _header('Offer Value')),
                          Expanded(flex: 2, child: _header('Eligibility')),
                          SizedBox(width: 96, child: _header('Start Date')),
                          SizedBox(width: 96, child: _header('End Date')),
                          SizedBox(
                            width: 74,
                            child: _header('Per Cust', alignEnd: true),
                          ),
                          SizedBox(
                            width: 82,
                            child: _header('Usage', alignEnd: true),
                          ),
                          SizedBox(
                            width: 98,
                            child: _header('Discount', alignEnd: true),
                          ),
                          SizedBox(width: 102, child: _header('Status')),
                          SizedBox(
                            width: 142,
                            child: _header('Actions', alignEnd: true),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    ...offers.asMap().entries.map((entry) {
                      final index = entry.key;
                      final offer = entry.value;
                      return _buildDesktopRow(
                        offer: offer,
                        isLast: index == offers.length - 1,
                      );
                    }),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _header(String text, {bool alignEnd = false}) {
    return BaseText(
      value: text,
      showTranslation: false,
      textAlign: alignEnd ? TextAlign.right : TextAlign.left,
      style: boldTextStyle(
        fontSize: fontSize12,
        color: AppColors.textSecondary,
      ),
    );
  }

  Widget _buildDesktopRow({
    required AdminOfferModel offer,
    required bool isLast,
  }) {
    final isActive = offer.status == AdminOfferStatus.active;

    return InkWell(
      key: Key('admin_offer_row_${offer.id}'),
      onTap: () => onViewDetails(offer),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 100,
              child: BaseText(
                value: offer.id,
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.primary,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseText(
                      value: offer.name,
                      showTranslation: false,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: boldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (offer.offerCode != null) ...[
                      const SizedBox(height: 2),
                      BaseText(
                        value: 'Code: ${offer.offerCode}',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: BaseText(
                  value: offer.offerType.label,
                  showTranslation: false,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: regularTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: BaseText(
                  value: offer.formattedOfferValue,
                  showTranslation: false,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: boldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: BaseText(
                  value: offer.eligibility.label,
                  showTranslation: false,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: regularTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 96,
              child: BaseText(
                value: offer.formattedStartDate,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            SizedBox(
              width: 96,
              child: BaseText(
                value: offer.formattedEndDate,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            SizedBox(
              width: 74,
              child: BaseText(
                value: '${offer.maxUsagePerCustomer}x',
                showTranslation: false,
                textAlign: TextAlign.right,
                style: semiBoldTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            SizedBox(
              width: 82,
              child: BaseText(
                value: '${offer.totalUsageCount}',
                showTranslation: false,
                textAlign: TextAlign.right,
                style: boldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            SizedBox(
              width: 98,
              child: BaseText(
                value: offer.formattedDiscountGiven,
                showTranslation: false,
                textAlign: TextAlign.right,
                style: boldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.delivered,
                ),
              ),
            ),
            SizedBox(
              width: 102,
              child: Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: OfferStatusBadge(status: offer.status),
                ),
              ),
            ),
            SizedBox(
              width: 142,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    key: Key('admin_offer_details_${offer.id}'),
                    tooltip: 'Offer details',
                    onPressed: () => onViewDetails(offer),
                    icon: const Icon(
                      Icons.visibility_outlined,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                  IconButton(
                    key: Key('admin_offer_edit_${offer.id}'),
                    tooltip: 'Edit offer',
                    onPressed: () => onEditOffer(offer),
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: AppColors.info,
                    ),
                  ),
                  Switch.adaptive(
                    key: Key('admin_offer_toggle_${offer.id}'),
                    value: isActive,
                    activeThumbColor: AppColors.surface,
                    activeTrackColor: AppColors.primary,
                    onChanged: (_) => onToggleOffer(offer),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileOfferCard extends StatelessWidget {
  const _MobileOfferCard({
    required this.offer,
    required this.onView,
    required this.onEdit,
    required this.onToggle,
  });

  final AdminOfferModel offer;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final isActive = offer.status == AdminOfferStatus.active;

    return InkWell(
      key: Key('admin_offer_card_${offer.id}'),
      onTap: onView,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: offer.name,
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      BaseText(
                        value:
                            '${offer.id}${offer.offerCode != null ? ' • Code: ${offer.offerCode}' : ''}',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                OfferStatusBadge(status: offer.status),
              ],
            ),
            const SizedBox(height: 8),
            BaseText(
              value:
                  '${offer.offerType.label} • ${offer.formattedOfferValue}',
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize13,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            BaseText(
              value:
                  '${offer.formattedStartDate} → ${offer.formattedEndDate} • Limit: ${offer.maxUsagePerCustomer}x/customer',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            BaseText(
              value:
                  'Used ${offer.totalUsageCount} times (${offer.totalCustomersUsed} customers) • Discount: ${offer.formattedDiscountGiven}',
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize12,
                color: AppColors.delivered,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: onView,
                  child: BaseText(
                    value: 'Details',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: onEdit,
                  child: BaseText(
                    value: 'Edit',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Switch.adaptive(
                  value: isActive,
                  activeThumbColor: AppColors.surface,
                  activeTrackColor: AppColors.primary,
                  onChanged: (_) => onToggle(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
