import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_offer_model.dart';

/// Offer Usage Analytics section clearly marked as dummy/demo data.
class OfferUsageAnalyticsSection extends StatelessWidget {
  const OfferUsageAnalyticsSection({
    super.key,
    required this.offers,
  });

  final List<AdminOfferModel> offers;

  @override
  Widget build(BuildContext context) {
    final maxDiscount = offers.isEmpty
        ? 1.0
        : offers
              .map((o) => o.totalDiscountGivenInr)
              .reduce((a, b) => a > b ? a : b)
              .clamp(1.0, double.infinity);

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
                    value: 'Offer Usage Analytics (Demo / Dummy Data)',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  BaseText(
                    value:
                        'Sample redemption trends, customer counts, limits, and illustrative discounts given.',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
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
                  value: 'DEMO ANALYTICS',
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
          if (offers.isEmpty)
            BaseText(
              value: 'No offers in current filter to analyze.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 900 ? 2 : 1;
                const spacing = 12.0;
                final cardWidth = columns == 1
                    ? constraints.maxWidth
                    : (constraints.maxWidth - spacing) / 2;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: offers.map((offer) {
                    final limitRatio = offer.limitUsageRatio;
                    final discountBarRatio =
                        (offer.totalDiscountGivenInr / maxDiscount).clamp(
                          0.04,
                          1.0,
                        );
                    final peakTrend = offer.sampleTrendCounts.isEmpty
                        ? 1
                        : offer.sampleTrendCounts
                              .reduce((a, b) => a > b ? a : b)
                              .clamp(1, 999999);

                    return SizedBox(
                      width: cardWidth,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: BaseText(
                                    value: offer.offerCode != null
                                        ? '${offer.offerCode} — ${offer.name}'
                                        : offer.name,
                                    showTranslation: false,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: boldTextStyle(
                                      fontSize: fontSize14,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                BaseText(
                                  value: offer.formattedDiscountGiven,
                                  showTranslation: false,
                                  style: boldTextStyle(
                                    fontSize: fontSize14,
                                    color: AppColors.delivered,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              children: [
                                BaseText(
                                  value:
                                      'Customers: ${offer.totalCustomersUsed}',
                                  showTranslation: false,
                                  style: mediumTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                BaseText(
                                  value:
                                      'Redemptions: ${offer.totalUsageCount}',
                                  showTranslation: false,
                                  style: mediumTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                BaseText(
                                  value: offer.overallUsageLimit != null
                                      ? 'Limit: ${offer.totalUsageCount} / ${offer.overallUsageLimit}'
                                      : 'Limit: No cap',
                                  showTranslation: false,
                                  style: semiBoldTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: limitRatio ?? discountBarRatio,
                                minHeight: 7,
                                backgroundColor: AppColors.surface,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                BaseText(
                                  value: 'Sample 6-week trend:',
                                  showTranslation: false,
                                  style: regularTextStyle(
                                    fontSize: fontSize11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: SizedBox(
                                    height: 26,
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: offer.sampleTrendCounts
                                          .map((count) {
                                            final h = count == 0
                                                ? 3.0
                                                : ((count / peakTrend) * 24)
                                                      .clamp(4.0, 24.0);
                                            return Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 2,
                                                    ),
                                                child: Container(
                                                  height: h,
                                                  decoration: BoxDecoration(
                                                    color: count == 0
                                                        ? AppColors.border
                                                        : AppColors.primary
                                                              .withValues(
                                                                alpha: 0.85,
                                                              ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          3,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            );
                                          })
                                          .toList(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}
