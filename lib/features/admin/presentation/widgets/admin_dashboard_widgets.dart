import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/admin_dashboard_models.dart';

/// Responsive grid of the 7 Admin KPI summary cards.
class AdminSummaryMetricsGrid extends StatelessWidget {
  const AdminSummaryMetricsGrid({
    super.key,
    required this.metrics,
    required this.isMobile,
    required this.isDesktop,
  });

  final List<AdminSummaryMetric> metrics;
  final bool isMobile;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = isMobile ? 1 : (isDesktop ? 4 : 2);
        const spacing = 12.0;
        final cardWidth = columns == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - (spacing * (columns - 1))) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: metrics
              .map(
                (metric) => SizedBox(
                  width: cardWidth,
                  child: _AdminMetricCard(metric: metric),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _AdminMetricCard extends StatelessWidget {
  const _AdminMetricCard({required this.metric});

  final AdminSummaryMetric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: metric.accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(metric.icon, color: metric.accentColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: metric.label,
                  showTranslation: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: mediumTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 3),
                BaseText(
                  value: metric.value,
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize22,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                BaseText(
                  value: metric.subtitle,
                  showTranslation: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: regularTextStyle(
                    fontSize: fontSize11,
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

/// Quick Actions bar navigating to placeholder modules.
class AdminQuickActionsCard extends StatelessWidget {
  const AdminQuickActionsCard({
    super.key,
    required this.onNavigate,
  });

  final ValueChanged<AdminNavSection> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: 'Quick Actions',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _QuickActionButton(
                actionKey: const Key('admin_quick_add_product'),
                icon: Icons.add_box_outlined,
                label: 'Add Product',
                isPrimary: true,
                onTap: () => onNavigate(AdminNavSection.products),
              ),
              _QuickActionButton(
                actionKey: const Key('admin_quick_add_customer'),
                icon: Icons.person_add_alt_1_outlined,
                label: 'Add Customer',
                onTap: () => onNavigate(AdminNavSection.customers),
              ),
              _QuickActionButton(
                actionKey: const Key('admin_quick_add_rider'),
                icon: Icons.delivery_dining_outlined,
                label: 'Add Rider',
                onTap: () => onNavigate(AdminNavSection.riders),
              ),
              _QuickActionButton(
                actionKey: const Key('admin_quick_view_demand'),
                icon: Icons.assignment_outlined,
                label: 'View Demand Sheet',
                onTap: () => onNavigate(AdminNavSection.demand),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.actionKey,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isPrimary = false,
  });

  final Key actionKey;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    if (isPrimary) {
      return ElevatedButton.icon(
        key: actionKey,
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.surface,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
        icon: Icon(icon, size: 17),
        label: Text(
          label,
          style: semiBoldTextStyle(
            fontSize: fontSize13,
            color: AppColors.surface,
          ),
        ),
      );
    }

    return OutlinedButton.icon(
      key: actionKey,
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.border),
        backgroundColor: AppColors.background,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
        ),
      ),
      icon: Icon(icon, size: 17, color: AppColors.primary),
      label: Text(
        label,
        style: semiBoldTextStyle(
          fontSize: fontSize13,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

/// Today's Delivery Overview with counts, visual progress, and rider route summary.
class AdminTodaysDeliveryOverviewCard extends StatelessWidget {
  const AdminTodaysDeliveryOverviewCard({
    super.key,
    required this.routes,
    required this.isMobile,
  });

  final List<AdminRiderRouteSummaryItem> routes;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
                child: BaseText(
                  value: "Today's Delivery Overview",
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize16,
                    color: AppColors.textPrimary,
                  ),
                ),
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
                  value: '80.6% Progress (Demo)',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize11,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: const [
              _OverviewCountChip(
                label: 'Assigned',
                count: '920',
                color: AppColors.primary,
              ),
              _OverviewCountChip(
                label: 'Delivered',
                count: '742',
                color: AppColors.delivered,
              ),
              _OverviewCountChip(
                label: 'Pending',
                count: '154',
                color: AppColors.pending,
              ),
              _OverviewCountChip(
                label: 'Not Delivered',
                count: '24',
                color: AppColors.notDelivered,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: const LinearProgressIndicator(
              value: 0.806,
              minHeight: 10,
              backgroundColor: AppColors.background,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.delivered),
            ),
          ),
          const SizedBox(height: 18),
          BaseText(
            value: 'Route-Wise Rider Summary',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize14,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (isMobile)
            ...routes.map((route) => _MobileRiderSummaryTile(route: route))
          else
            _DesktopRiderSummaryTable(routes: routes),
        ],
      ),
    );
  }
}

class _OverviewCountChip extends StatelessWidget {
  const _OverviewCountChip({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final String count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BaseText(
            value: '$label: ',
            showTranslation: false,
            style: mediumTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          BaseText(
            value: count,
            showTranslation: false,
            style: boldTextStyle(fontSize: fontSize13, color: color),
          ),
        ],
      ),
    );
  }
}

class _DesktopRiderSummaryTable extends StatelessWidget {
  const _DesktopRiderSummaryTable({required this.routes});

  final List<AdminRiderRouteSummaryItem> routes;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: const BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: BaseText(
                    value: 'Rider & Route',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: BaseText(
                    value: 'Assigned',
                    showTranslation: false,
                    textAlign: TextAlign.center,
                    style: boldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: BaseText(
                    value: 'Delivered',
                    showTranslation: false,
                    textAlign: TextAlign.center,
                    style: boldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.delivered,
                    ),
                  ),
                ),
                Expanded(
                  child: BaseText(
                    value: 'Pending',
                    showTranslation: false,
                    textAlign: TextAlign.center,
                    style: boldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.pending,
                    ),
                  ),
                ),
                Expanded(
                  child: BaseText(
                    value: 'Failed',
                    showTranslation: false,
                    textAlign: TextAlign.center,
                    style: boldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.notDelivered,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ...routes.map(
            (route) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BaseText(
                          value: route.riderName,
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        BaseText(
                          value: route.routeName,
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: BaseText(
                      value: '${route.assignedCount}',
                      showTranslation: false,
                      textAlign: TextAlign.center,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: BaseText(
                      value: '${route.deliveredCount}',
                      showTranslation: false,
                      textAlign: TextAlign.center,
                      style: boldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.delivered,
                      ),
                    ),
                  ),
                  Expanded(
                    child: BaseText(
                      value: '${route.pendingCount}',
                      showTranslation: false,
                      textAlign: TextAlign.center,
                      style: boldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.pending,
                      ),
                    ),
                  ),
                  Expanded(
                    child: BaseText(
                      value: '${route.notDeliveredCount}',
                      showTranslation: false,
                      textAlign: TextAlign.center,
                      style: boldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.notDelivered,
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

class _MobileRiderSummaryTile extends StatelessWidget {
  const _MobileRiderSummaryTile({required this.route});

  final AdminRiderRouteSummaryItem route;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
            value: route.riderName,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize14,
              color: AppColors.textPrimary,
            ),
          ),
          BaseText(
            value: route.routeName,
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _OverviewCountChip(
                label: 'Assigned',
                count: '${route.assignedCount}',
                color: AppColors.primary,
              ),
              _OverviewCountChip(
                label: 'Delivered',
                count: '${route.deliveredCount}',
                color: AppColors.delivered,
              ),
              _OverviewCountChip(
                label: 'Pending',
                count: '${route.pendingCount}',
                color: AppColors.pending,
              ),
              _OverviewCountChip(
                label: 'Failed',
                count: '${route.notDeliveredCount}',
                color: AppColors.notDelivered,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tomorrow's Demand Preview card with View Full Demand Sheet navigation button.
class AdminTomorrowDemandPreviewCard extends StatelessWidget {
  const AdminTomorrowDemandPreviewCard({
    super.key,
    required this.items,
    required this.isMobile,
    required this.onViewFullDemandSheet,
  });

  final List<AdminTomorrowDemandItem> items;
  final bool isMobile;
  final VoidCallback onViewFullDemandSheet;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
                child: BaseText(
                  value: "Tomorrow's Demand Preview",
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize16,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (!isMobile)
                TextButton.icon(
                  key: const Key('admin_view_full_demand_button'),
                  onPressed: onViewFullDemandSheet,
                  icon: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  label: Text(
                    'View Full Demand Sheet',
                    style: boldTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (isMobile)
            ...items.map(
              (item) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: BaseText(
                            value: item.productName,
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        _DemandStatusPill(status: item.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    BaseText(
                      value: '${item.unit} • ${item.totalQuantity}',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(11),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: BaseText(
                            value: 'Product',
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: BaseText(
                            value: 'Unit',
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: BaseText(
                            value: 'Quantity',
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: BaseText(
                            value: 'Status',
                            showTranslation: false,
                            textAlign: TextAlign.end,
                            style: boldTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  ...items.map(
                    (item) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: BaseText(
                              value: item.productName,
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: BaseText(
                              value: item.unit,
                              showTranslation: false,
                              style: regularTextStyle(
                                fontSize: fontSize12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: BaseText(
                              value: item.totalQuantity,
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: _DemandStatusPill(status: item.status),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (isMobile) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                key: const Key('admin_view_full_demand_button'),
                onPressed: onViewFullDemandSheet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.surface,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'View Full Demand Sheet',
                    style: semiBoldTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.surface,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DemandStatusPill extends StatelessWidget {
  const _DemandStatusPill({required this.status});

  final AdminDemandStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: status.color.withValues(alpha: 0.35)),
      ),
      child: BaseText(
        value: status.label,
        showTranslation: false,
        style: boldTextStyle(fontSize: fontSize11, color: status.color),
      ),
    );
  }
}

/// Recent Activity feed card.
class AdminRecentActivityCard extends StatelessWidget {
  const AdminRecentActivityCard({
    super.key,
    required this.activities,
  });

  final List<AdminRecentActivityItem> activities;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: 'Recent Activity',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...activities.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: item.tintColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(item.icon, size: 18, color: item.tintColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: BaseText(
                                value: item.title,
                                showTranslation: false,
                                style: boldTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            BaseText(
                              value: item.timestamp,
                              showTranslation: false,
                              style: mediumTextStyle(
                                fontSize: fontSize11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        BaseText(
                          value: item.description,
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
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

/// Temporary placeholder screen displayed for upcoming Admin modules 2-10.
class AdminModulePlaceholderView extends StatelessWidget {
  const AdminModulePlaceholderView({
    super.key,
    required this.section,
    required this.onBackToDashboard,
  });

  final AdminNavSection section;
  final VoidCallback onBackToDashboard;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    section.activeIcon,
                    size: 30,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 14),
                BaseText(
                  value: '${section.label} Module',
                  showTranslation: false,
                  textAlign: TextAlign.center,
                  style: boldTextStyle(
                    fontSize: fontSize20,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: BaseText(
                    value: 'Module Placeholder (Static UI Preview)',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize11,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                BaseText(
                  value: section.placeholderDescription,
                  showTranslation: false,
                  textAlign: TextAlign.center,
                  style: regularTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                AppButton(
                  key: const Key('admin_placeholder_back_dashboard'),
                  text: 'Back to Dashboard',
                  height: 44,
                  borderRadius: 10,
                  onPressed: onBackToDashboard,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
