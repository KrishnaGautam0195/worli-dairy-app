import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../models/admin_dashboard_models.dart';
import '../../widgets/admin_dashboard_widgets.dart';
import '../models/admin_report_model.dart';

/// Displays the 6 Reports & Analytics KPI summary cards for the selected period.
class ReportOverviewCards extends StatelessWidget {
  const ReportOverviewCards({
    super.key,
    required this.dataset,
    required this.isMobile,
    required this.isDesktop,
  });

  final AdminReportDataset dataset;
  final bool isMobile;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      AdminSummaryMetric(
        label: 'Total Revenue (Demo)',
        value: formatReportInr(dataset.totalRevenueInr),
        icon: Icons.currency_rupee_rounded,
        accentColor: AppColors.primary,
        subtitle: 'Sample period net total',
      ),
      AdminSummaryMetric(
        label: 'Total Deliveries',
        value: '${dataset.totalDeliveries}',
        icon: Icons.local_shipping_rounded,
        accentColor: AppColors.info,
        subtitle: 'Scheduled stops in period',
      ),
      AdminSummaryMetric(
        label: 'Successfully Delivered',
        value: '${dataset.deliveredCount}',
        icon: Icons.check_circle_rounded,
        accentColor: AppColors.delivered,
        subtitle: 'Completed sample stops',
      ),
      AdminSummaryMetric(
        label: 'Not Delivered',
        value: '${dataset.notDeliveredCount}',
        icon: Icons.cancel_rounded,
        accentColor: AppColors.notDelivered,
        subtitle: 'Marked with exception',
      ),
      AdminSummaryMetric(
        label: 'Delivery Success Rate',
        value: '${dataset.deliverySuccessRate.toStringAsFixed(1)}%',
        icon: Icons.trending_up_rounded,
        accentColor: AppColors.delivered,
        subtitle: '${dataset.pendingCount} pending stops',
      ),
      AdminSummaryMetric(
        label: 'Wallet Transactions',
        value: '${dataset.totalWalletTransactions}',
        icon: Icons.account_balance_wallet_rounded,
        accentColor: AppColors.reward,
        subtitle: 'Demo wallet entries',
      ),
    ];

    return AdminSummaryMetricsGrid(
      metrics: metrics,
      isMobile: isMobile,
      isDesktop: isDesktop,
    );
  }
}
