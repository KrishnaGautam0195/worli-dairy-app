import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'admin_offer_form_screen.dart';
import 'models/admin_offer_model.dart';
import 'models/admin_offers_store.dart';
import 'widgets/offer_status_badge.dart';
import 'widgets/offer_usage_analytics_section.dart';

/// Dedicated Admin Offer Details screen showing configuration, usage rules, and analytics.
class AdminOfferDetailsScreen extends StatelessWidget {
  const AdminOfferDetailsScreen({
    super.key,
    required this.offerId,
    required this.store,
  });

  final String offerId;
  final AdminOffersStore store;

  Future<void> _editOffer(BuildContext context, AdminOfferModel offer) async {
    final updated = await Navigator.of(context).push<AdminOfferModel>(
      MaterialPageRoute<AdminOfferModel>(
        builder: (_) => AdminOfferFormScreen(initialOffer: offer),
      ),
    );

    if (!context.mounted || updated == null) return;
    store.updateOffer(updated);
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${updated.name} updated successfully.'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _toggleOfferStatus(
    BuildContext context,
    AdminOfferModel offer,
  ) async {
    final confirmed = await confirmOfferStatusDialog(
      context: context,
      offer: offer,
    );
    if (!context.mounted || !confirmed) return;

    final updated = store.toggleEnableDisable(offer.id);
    if (updated == null) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            '${updated.name} status updated to ${updated.status.label}.',
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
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
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final offer = store.findById(offerId);
          if (offer == null) {
            return Center(
              child: BaseText(
                value: 'Offer record not found.',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize15,
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }

          final isActive = offer.status == AdminOfferStatus.active;

          return LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 640;

              return SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1180),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            key: const Key('admin_offer_details_back'),
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            label: BaseText(
                              value: 'Back to Offers Management',
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: EdgeInsets.all(isMobile ? 16 : 22),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Wrap(
                                spacing: 14,
                                runSpacing: 12,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 660,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Wrap(
                                          spacing: 10,
                                          runSpacing: 6,
                                          crossAxisAlignment:
                                              WrapCrossAlignment.center,
                                          children: [
                                            BaseText(
                                              value: offer.name,
                                              showTranslation: false,
                                              style: boldTextStyle(
                                                fontSize: isMobile
                                                    ? fontSize19
                                                    : fontSize22,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            OfferStatusBadge(
                                              status: offer.status,
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        BaseText(
                                          value: offer.offerCode != null
                                              ? '${offer.id} • Code: ${offer.offerCode}'
                                              : offer.id,
                                          showTranslation: false,
                                          style: semiBoldTextStyle(
                                            fontSize: fontSize13,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        BaseText(
                                          value: offer.description,
                                          showTranslation: false,
                                          style: regularTextStyle(
                                            fontSize: fontSize13,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      OutlinedButton(
                                        key: const Key(
                                          'admin_offer_details_toggle_btn',
                                        ),
                                        onPressed: () =>
                                            _toggleOfferStatus(context, offer),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: isActive
                                              ? AppColors.error
                                              : AppColors.primary,
                                          side: BorderSide(
                                            color: isActive
                                                ? AppColors.error
                                                : AppColors.primary,
                                          ),
                                          minimumSize: const Size(0, 42),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        child: BaseText(
                                          value: isActive
                                              ? 'Disable Offer'
                                              : 'Enable Offer',
                                          showTranslation: false,
                                          style: semiBoldTextStyle(
                                            fontSize: fontSize13,
                                            color: isActive
                                                ? AppColors.error
                                                : AppColors.primary,
                                          ),
                                        ),
                                      ),
                                      AppButton(
                                        key: const Key(
                                          'admin_offer_details_edit_btn',
                                        ),
                                        text: 'Edit Offer',
                                        leadingIcon: const Icon(
                                          Icons.edit_outlined,
                                          size: 17,
                                          color: AppColors.surface,
                                        ),
                                        onPressed: () =>
                                            _editOffer(context, offer),
                                        height: 42,
                                        borderRadius: 12,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  _detailBox(
                                    'Offer Type',
                                    offer.offerType.label,
                                  ),
                                  _detailBox(
                                    'Offer Value',
                                    offer.formattedOfferValue,
                                  ),
                                  _detailBox(
                                    'Eligibility',
                                    offer.eligibility.label,
                                  ),
                                  if (offer.minPurchaseOrRechargeInr != null)
                                    _detailBox(
                                      'Min Purchase / Recharge',
                                      formatOfferInr(
                                        offer.minPurchaseOrRechargeInr!,
                                      ),
                                    ),
                                  _detailBox(
                                    'Start Date',
                                    offer.formattedStartDate,
                                  ),
                                  _detailBox('End Date', offer.formattedEndDate),
                                  _detailBox(
                                    'Usage Limit / Customer',
                                    '${offer.maxUsagePerCustomer} per customer',
                                  ),
                                  _detailBox(
                                    'Overall Usage Limit',
                                    offer.overallUsageLimit != null
                                        ? '${offer.overallUsageLimit} redemptions'
                                        : 'Unlimited',
                                  ),
                                  _detailBox(
                                    'Customers Used (Demo)',
                                    '${offer.totalCustomersUsed}',
                                  ),
                                  _detailBox(
                                    'Total Redemptions (Demo)',
                                    '${offer.totalUsageCount}',
                                  ),
                                  _detailBox(
                                    'Total Discount / Bonus (Demo)',
                                    offer.formattedDiscountGiven,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        OfferUsageAnalyticsSection(offers: [offer]),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _detailBox(String label, String value) {
    return Container(
      constraints: const BoxConstraints(minWidth: 210),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: label,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          BaseText(
            value: value,
            showTranslation: false,
            style: semiBoldTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
