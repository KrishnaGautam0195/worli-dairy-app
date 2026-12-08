import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../riders/widgets/rider_status_badge.dart';
import '../models/admin_delivery_model.dart';

/// Route-wise delivery monitoring table on desktop and cards on tablet/mobile.
class DeliveryRouteTable extends StatelessWidget {
  const DeliveryRouteTable({
    super.key,
    required this.routes,
    required this.isDesktop,
    required this.onOpenRoute,
  });

  final List<AdminDeliveryRouteSummary> routes;
  final bool isDesktop;
  final ValueChanged<AdminDeliveryRouteSummary> onOpenRoute;

  @override
  Widget build(BuildContext context) {
    if (!isDesktop) {
      return Column(
        children: routes
            .map(
              (summary) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _MobileRouteCard(
                  summary: summary,
                  onOpen: () => onOpenRoute(summary),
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
          final tableWidth = constraints.maxWidth < 1040
              ? 1040.0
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
                          SizedBox(width: 100, child: _header('Route ID')),
                          Expanded(flex: 3, child: _header('Route Name')),
                          Expanded(flex: 2, child: _header('Assigned Rider')),
                          SizedBox(
                            width: 68,
                            child: _header('Stops', alignEnd: true),
                          ),
                          SizedBox(
                            width: 82,
                            child: _header('Delivered', alignEnd: true),
                          ),
                          SizedBox(
                            width: 78,
                            child: _header('Pending', alignEnd: true),
                          ),
                          SizedBox(
                            width: 92,
                            child: _header('Not Deliv.', alignEnd: true),
                          ),
                          SizedBox(
                            width: 150,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 14),
                              child: _header('Progress'),
                            ),
                          ),
                          SizedBox(width: 98, child: _header('Status')),
                          SizedBox(
                            width: 112,
                            child: _header('Action', alignEnd: true),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    ...routes.asMap().entries.map((entry) {
                      final index = entry.key;
                      final summary = entry.value;
                      return _buildDesktopRow(
                        summary: summary,
                        isLast: index == routes.length - 1,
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
    required AdminDeliveryRouteSummary summary,
    required bool isLast,
  }) {
    final progress = summary.completionPercent;

    return InkWell(
      key: Key('admin_delivery_route_row_${summary.route.id}'),
      onTap: () => onOpenRoute(summary),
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
                value: summary.route.id,
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.primary,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BaseText(
                    value: summary.route.name,
                    showTranslation: false,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: boldTextStyle(
                      fontSize: fontSize14,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  BaseText(
                    value: summary.route.deliveryArea,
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
              flex: 2,
              child: BaseText(
                value: summary.rider?.name ?? 'Unassigned',
                showTranslation: false,
                style: mediumTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            SizedBox(
              width: 68,
              child: BaseText(
                value: '${summary.totalStops}',
                showTranslation: false,
                textAlign: TextAlign.right,
                style: boldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            SizedBox(
              width: 82,
              child: BaseText(
                value: '${summary.deliveredCount}',
                showTranslation: false,
                textAlign: TextAlign.right,
                style: boldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.delivered,
                ),
              ),
            ),
            SizedBox(
              width: 78,
              child: BaseText(
                value: '${summary.pendingCount}',
                showTranslation: false,
                textAlign: TextAlign.right,
                style: boldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.pending,
                ),
              ),
            ),
            SizedBox(
              width: 92,
              child: BaseText(
                value: '${summary.notDeliveredCount}',
                showTranslation: false,
                textAlign: TextAlign.right,
                style: boldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.notDelivered,
                ),
              ),
            ),
            SizedBox(
              width: 150,
              child: Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseText(
                      value: '${progress.toStringAsFixed(0)}%',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: (progress / 100).clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: AppColors.background,
                        color: AppColors.delivered,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 98,
              child: Align(
                alignment: Alignment.centerLeft,
                child: RiderRouteStatusPill(
                  label: summary.route.status.label,
                  isPositive: summary.route.isActive,
                ),
              ),
            ),
            SizedBox(
              width: 112,
              child: Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton(
                  key: Key('admin_delivery_open_route_${summary.route.id}'),
                  onPressed: () => onOpenRoute(summary),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  child: BaseText(
                    value: 'Open Route',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileRouteCard extends StatelessWidget {
  const _MobileRouteCard({
    required this.summary,
    required this.onOpen,
  });

  final AdminDeliveryRouteSummary summary;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final progress = summary.completionPercent;

    return InkWell(
      key: Key('admin_delivery_route_card_${summary.route.id}'),
      onTap: onOpen,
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
                        value: summary.route.name,
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      BaseText(
                        value:
                            '${summary.route.id} • Rider: ${summary.rider?.name ?? 'Unassigned'}',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                RiderRouteStatusPill(
                  label: summary.route.status.label,
                  isPositive: summary.route.isActive,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 6,
              children: [
                _pillCount('Stops: ${summary.totalStops}', AppColors.textPrimary),
                _pillCount('Delivered: ${summary.deliveredCount}', AppColors.delivered),
                _pillCount('Pending: ${summary.pendingCount}', AppColors.pending),
                _pillCount('Not Deliv.: ${summary.notDeliveredCount}', AppColors.notDelivered),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (progress / 100).clamp(0.0, 1.0),
                minHeight: 7,
                backgroundColor: AppColors.background,
                color: AppColors.delivered,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BaseText(
                  value: '${progress.toStringAsFixed(0)}% complete',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.primary,
                  ),
                ),
                OutlinedButton(
                  onPressed: onOpen,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                  ),
                  child: BaseText(
                    value: 'Open Route',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pillCount(String label, Color color) {
    return BaseText(
      value: label,
      showTranslation: false,
      style: boldTextStyle(fontSize: fontSize12, color: color),
    );
  }
}
