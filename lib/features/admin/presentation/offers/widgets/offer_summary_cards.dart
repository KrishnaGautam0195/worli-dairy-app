import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../models/admin_dashboard_models.dart';
import '../../widgets/admin_dashboard_widgets.dart';
import '../models/admin_offer_model.dart';

/// Displays the 6 Offers Management KPI summary cards from local dummy offers.
class OfferSummaryCards extends StatelessWidget {
  const OfferSummaryCards({
    super.key,
    required this.offers,
    required this.isMobile,
    required this.isDesktop,
  });

  final List<AdminOfferModel> offers;
  final bool isMobile;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final total = offers.length;
    final active =
        offers.where((o) => o.status == AdminOfferStatus.active).length;
    final scheduled =
        offers.where((o) => o.status == AdminOfferStatus.scheduled).length;
    final disabledOrExpired =
        offers.where((o) => o.status.isDisabledOrExpired).length;
    final totalCustomersUsed = offers.fold<int>(
      0,
      (sum, o) => sum + o.totalCustomersUsed,
    );
    final totalDiscounts = offers.fold<double>(
      0.0,
      (sum, o) => sum + o.totalDiscountGivenInr,
    );

    final metrics = [
      AdminSummaryMetric(
        label: 'Total Offers',
        value: '$total',
        icon: Icons.local_offer_rounded,
        accentColor: AppColors.primary,
        subtitle: 'Configured demo offers',
      ),
      AdminSummaryMetric(
        label: 'Active Offers',
        value: '$active',
        icon: Icons.check_circle_rounded,
        accentColor: AppColors.delivered,
        subtitle: 'Live in demo catalog',
      ),
      AdminSummaryMetric(
        label: 'Scheduled Offers',
        value: '$scheduled',
        icon: Icons.event_available_rounded,
        accentColor: AppColors.info,
        subtitle: 'Upcoming start dates',
      ),
      AdminSummaryMetric(
        label: 'Disabled / Expired',
        value: '$disabledOrExpired',
        icon: Icons.pause_circle_rounded,
        accentColor: AppColors.error,
        subtitle: 'Inactive campaigns',
      ),
      AdminSummaryMetric(
        label: 'Customers Used',
        value: '$totalCustomersUsed',
        icon: Icons.people_alt_rounded,
        accentColor: AppColors.reward,
        subtitle: 'Sample redemptions',
      ),
      AdminSummaryMetric(
        label: 'Discounts Given',
        value: formatOfferInr(totalDiscounts),
        icon: Icons.savings_rounded,
        accentColor: AppColors.primary,
        subtitle: 'Demo discount value',
      ),
    ];

    return AdminSummaryMetricsGrid(
      metrics: metrics,
      isMobile: isMobile,
      isDesktop: isDesktop,
    );
  }
}
