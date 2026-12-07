import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/offer_reward_presentation_item.dart';
import 'consumer_dashboard_widgets.dart';

class OfferListingCard extends StatelessWidget {
  final OfferPresentationItem offer;
  final VoidCallback onViewDetails;

  const OfferListingCard({
    super.key,
    required this.offer,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.32),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  offer.icon,
                  size: 24,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: BaseText(
                            value: offer.exampleTag,
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize10,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: BaseText(
                            value: offer.offerType,
                            showTranslation: false,
                            style: mediumTextStyle(
                              fontSize: fontSize10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    BaseText(
                      value: offer.title,
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize16,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          BaseText(
            value: offer.description,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: offer.terms,
                  showTranslation: false,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: regularTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value: offer.validityPlaceholder,
                  showTranslation: false,
                  style: mediumTextStyle(
                    fontSize: fontSize11,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            key: Key('offer_details_${offer.id}'),
            text: 'View Offer Details',
            width: double.infinity,
            height: 42,
            borderRadius: 12,
            backgroundColor: AppColors.primary,
            textColor: AppColors.surface,
            trailingIcon: const Icon(
              Icons.arrow_forward_rounded,
              size: 17,
              color: AppColors.surface,
            ),
            onPressed: onViewDetails,
          ),
        ],
      ),
    );
  }
}

class SavingsPreviewCard extends StatelessWidget {
  final OfferPresentationItem offer;

  const SavingsPreviewCard({
    super.key,
    required this.offer,
  });

  @override
  Widget build(BuildContext context) {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.savings_outlined,
                size: 20,
                color: AppColors.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BaseText(
                  value: 'Savings Preview (Before Payment)',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize15,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          BaseText(
            value:
                'Illustrative breakdown shown before payment and in Wallet statements.',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          _row('Original Amount', offer.originalAmountLabel),
          _row('Offer Discount / Bonus', offer.discountOrBonusLabel),
          _row('Payable / Bonus Received', offer.payableOrBonusReceivedLabel),
          const Divider(height: 14, color: AppColors.border),
          _row(
            'Final Savings / Benefit',
            offer.finalSavingsLabel,
            highlight: true,
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: BaseText(
              value: label,
              showTranslation: false,
              style: highlight
                  ? semiBoldTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textPrimary,
                    )
                  : regularTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.textSecondary,
                    ),
            ),
          ),
          Expanded(
            child: BaseText(
              value: value,
              showTranslation: false,
              textAlign: TextAlign.right,
              style: semiBoldTextStyle(
                fontSize: fontSize13,
                color: highlight ? AppColors.success : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
