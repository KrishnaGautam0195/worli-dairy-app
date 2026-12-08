import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'models/admin_delivery_model.dart';
import 'models/admin_delivery_store.dart';
import 'widgets/delivery_status_badge.dart';
import 'widgets/delivery_stop_details_dialog.dart';

/// Admin route-level delivery monitoring details screen with stops and timeline.
class AdminDeliveryRouteDetailsScreen extends StatefulWidget {
  const AdminDeliveryRouteDetailsScreen({
    super.key,
    required this.dateId,
    required this.routeId,
    required this.store,
  });

  final String dateId;
  final String routeId;
  final AdminDeliveryStore store;

  @override
  State<AdminDeliveryRouteDetailsScreen> createState() =>
      _AdminDeliveryRouteDetailsScreenState();
}

class _AdminDeliveryRouteDetailsScreenState
    extends State<AdminDeliveryRouteDetailsScreen> {
  final TextEditingController _stopSearchController = TextEditingController();
  String _stopQuery = '';
  AdminDeliveryStopFilter _statusFilter = AdminDeliveryStopFilter.all;

  @override
  void dispose() {
    _stopSearchController.dispose();
    super.dispose();
  }

  List<AdminDeliveryStopRecord> _filterStops(
    List<AdminDeliveryStopRecord> allStops,
  ) {
    final query = _stopQuery.trim().toLowerCase();
    return allStops.where((stop) {
      if (query.isNotEmpty) {
        final matchesName = stop.customer.name.toLowerCase().contains(query);
        final matchesId = stop.customer.id.toLowerCase().contains(query);
        if (!matchesName && !matchesId) return false;
      }
      switch (_statusFilter) {
        case AdminDeliveryStopFilter.all:
          return true;
        case AdminDeliveryStopFilter.delivered:
          return stop.status == AdminDeliveryStopStatus.delivered;
        case AdminDeliveryStopFilter.pending:
          return stop.status == AdminDeliveryStopStatus.pending;
        case AdminDeliveryStopFilter.notDelivered:
          return stop.status == AdminDeliveryStopStatus.notDelivered;
      }
    }).toList();
  }

  void _openStopDialog({
    required AdminDeliveryRouteSummary summary,
    required AdminDeliveryStopRecord stop,
  }) {
    showDialog<void>(
      context: context,
      builder: (_) => DeliveryStopDetailsDialog(
        dateId: widget.dateId,
        routeId: widget.routeId,
        stopId: stop.id,
        riderName: summary.rider?.name ?? 'Unassigned Rider',
        store: widget.store,
        onUpdatedMessage: (msg) {
          ScaffoldMessenger.maybeOf(context)
            ?..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(msg),
                backgroundColor: AppColors.primary,
                behavior: SnackBarBehavior.floating,
              ),
            );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      activeSection: AdminNavSection.deliveries,
      onSelectSection: (section) {
        if (section == AdminNavSection.deliveries) {
          Navigator.of(context).pop();
          return;
        }
        Get.toNamed(section.route);
      },
      child: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final summary = widget.store.findRouteSummary(
            widget.dateId,
            widget.routeId,
          );
          if (summary == null) {
            return Center(
              child: BaseText(
                value: 'Delivery route record not found.',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize15,
                  color: AppColors.textSecondary,
                ),
              ),
            );
          }

          final visibleStops = _filterStops(summary.stops);

          return LayoutBuilder(
            builder: (context, constraints) {
              final isDesktop = constraints.maxWidth >= 960;
              final isMobile = constraints.maxWidth < 640;

              return SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1320),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            key: const Key('admin_delivery_route_back'),
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            label: BaseText(
                              value: 'Back to Delivery Monitoring',
                              showTranslation: false,
                              style: semiBoldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildRouteSummaryCard(
                          summary: summary,
                          isMobile: isMobile,
                        ),
                        const SizedBox(height: 16),
                        _buildStopFilterBar(
                          visibleCount: visibleStops.length,
                          totalCount: summary.stops.length,
                        ),
                        const SizedBox(height: 16),
                        if (visibleStops.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Center(
                              child: BaseText(
                                value: 'No stops match your search or status filter.',
                                showTranslation: false,
                                style: regularTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          )
                        else if (isDesktop)
                          _buildDesktopStopsTable(
                            summary: summary,
                            stops: visibleStops,
                          )
                        else
                          Column(
                            children: visibleStops
                                .map(
                                  (stop) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _buildMobileStopCard(
                                      summary: summary,
                                      stop: stop,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        const SizedBox(height: 16),
                        _buildRouteTimelineCard(summary.activities),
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

  Widget _buildRouteSummaryCard({
    required AdminDeliveryRouteSummary summary,
    required bool isMobile,
  }) {
    final rider = summary.rider;
    final rate = summary.completionPercent;

    return Container(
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
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BaseText(
                    value: summary.route.name,
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: isMobile ? fontSize19 : fontSize22,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  BaseText(
                    value:
                        '${summary.route.id} • Area: ${summary.route.deliveryArea} • Rider: ${rider?.name ?? 'Unassigned'} (${rider?.phone ?? 'No phone'})',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize13,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.border),
                ),
                child: BaseText(
                  value: '${rate.toStringAsFixed(1)}% Complete',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (rate / 100).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.background,
              color: AppColors.delivered,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              _miniMetric('Total Stops', '${summary.totalStops}', AppColors.textPrimary),
              _miniMetric('Delivered', '${summary.deliveredCount}', AppColors.delivered),
              _miniMetric('Pending', '${summary.pendingCount}', AppColors.pending),
              _miniMetric('Not Delivered', '${summary.notDeliveredCount}', AppColors.notDelivered),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniMetric(String label, String value, Color color) {
    return Container(
      constraints: const BoxConstraints(minWidth: 136),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
          const SizedBox(height: 2),
          BaseText(
            value: value,
            showTranslation: false,
            style: boldTextStyle(fontSize: fontSize17, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildStopFilterBar({
    required int visibleCount,
    required int totalCount,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: TextField(
              key: const Key('admin_delivery_stop_search_field'),
              controller: _stopSearchController,
              onChanged: (val) => setState(() => _stopQuery = val),
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Search stops by customer or ID...',
                prefixIcon: const Icon(Icons.search_rounded, size: 19),
                suffixIcon: _stopQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _stopSearchController.clear();
                          setState(() => _stopQuery = '');
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                      )
                    : null,
                filled: true,
                fillColor: AppColors.background,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AdminDeliveryStopFilter.values.map((filter) {
              final selected = _statusFilter == filter;
              return ChoiceChip(
                key: Key('admin_delivery_stop_filter_${filter.name}'),
                label: BaseText(
                  value: filter.label,
                  showTranslation: false,
                  style: mediumTextStyle(
                    fontSize: fontSize12,
                    color: selected ? AppColors.surface : AppColors.textPrimary,
                  ),
                ),
                selected: selected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.background,
                side: BorderSide(
                  color: selected ? AppColors.primary : AppColors.border,
                ),
                onSelected: (_) => setState(() => _statusFilter = filter),
              );
            }).toList(),
          ),
          BaseText(
            value: 'Showing $visibleCount of $totalCount stops',
            showTranslation: false,
            style: mediumTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopStopsTable({
    required AdminDeliveryRouteSummary summary,
    required List<AdminDeliveryStopRecord> stops,
  }) {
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
                          SizedBox(width: 68, child: _header('Stop #')),
                          Expanded(flex: 2, child: _header('Customer')),
                          Expanded(flex: 3, child: _header('Delivery Address')),
                          Expanded(flex: 3, child: _header('Products & Qty')),
                          Expanded(flex: 2, child: _header('Instructions')),
                          SizedBox(width: 124, child: _header('Status')),
                          SizedBox(
                            width: 150,
                            child: _header('Time / Reason'),
                          ),
                          SizedBox(
                            width: 96,
                            child: _header('Action', alignEnd: true),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    ...stops.asMap().entries.map((entry) {
                      final index = entry.key;
                      final stop = entry.value;

                      return InkWell(
                        key: Key('admin_delivery_stop_row_${stop.id}'),
                        onTap: () => _openStopDialog(
                          summary: summary,
                          stop: stop,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: index == stops.length - 1
                                ? null
                                : const Border(
                                    bottom: BorderSide(color: AppColors.border),
                                  ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 68,
                                child: BaseText(
                                  value: '#${stop.stopNumber}',
                                  showTranslation: false,
                                  style: boldTextStyle(
                                    fontSize: fontSize13,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    BaseText(
                                      value: stop.customer.name,
                                      showTranslation: false,
                                      style: boldTextStyle(
                                        fontSize: fontSize13,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    BaseText(
                                      value: stop.customer.id,
                                      showTranslation: false,
                                      style: regularTextStyle(
                                        fontSize: fontSize11,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: BaseText(
                                    value:
                                        '${stop.customer.address}, ${stop.customer.area}',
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
                                flex: 3,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: BaseText(
                                    value: stop.itemsSummary,
                                    showTranslation: false,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: semiBoldTextStyle(
                                      fontSize: fontSize12,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: BaseText(
                                    value: stop.instructions,
                                    showTranslation: false,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: regularTextStyle(
                                      fontSize: fontSize11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 124,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: DeliveryStatusBadge(
                                    status: stop.status,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 150,
                                child: BaseText(
                                  value: stop.deliveryTimestamp ??
                                      stop.notDeliveredReason?.label ??
                                      'Awaiting delivery',
                                  showTranslation: false,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: regularTextStyle(
                                    fontSize: fontSize11,
                                    color: stop.notDeliveredReason != null
                                        ? AppColors.notDelivered
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 96,
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: OutlinedButton(
                                    key: Key(
                                      'admin_delivery_stop_inspect_${stop.id}',
                                    ),
                                    onPressed: () => _openStopDialog(
                                      summary: summary,
                                      stop: stop,
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.primary,
                                      side: const BorderSide(
                                        color: AppColors.primary,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 8,
                                      ),
                                    ),
                                    child: BaseText(
                                      value: 'Inspect',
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

  Widget _buildMobileStopCard({
    required AdminDeliveryRouteSummary summary,
    required AdminDeliveryStopRecord stop,
  }) {
    return InkWell(
      key: Key('admin_delivery_stop_card_${stop.id}'),
      onTap: () => _openStopDialog(summary: summary, stop: stop),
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
                BaseText(
                  value: 'Stop #${stop.stopNumber} • ${stop.customer.name}',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                DeliveryStatusBadge(status: stop.status),
              ],
            ),
            const SizedBox(height: 4),
            BaseText(
              value: '${stop.customer.id} • ${stop.customer.address}',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 6),
            BaseText(
              value: 'Items: ${stop.itemsSummary}',
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize12,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            BaseText(
              value: 'Note: ${stop.instructions}',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize11,
                color: AppColors.textSecondary,
              ),
            ),
            if (stop.deliveryTimestamp != null ||
                stop.notDeliveredReason != null) ...[
              const SizedBox(height: 6),
              BaseText(
                value: stop.deliveryTimestamp ??
                    'Reason: ${stop.notDeliveredReason!.label}',
                showTranslation: false,
                style: mediumTextStyle(
                  fontSize: fontSize11,
                  color: stop.notDeliveredReason != null
                      ? AppColors.notDelivered
                      : AppColors.delivered,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRouteTimelineCard(List<AdminDeliveryRouteActivity> activities) {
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
          BaseText(
            value: 'Route Activity Timeline (Demo Data)',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize17,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          BaseText(
            value:
                'Illustrative delivery monitoring events updated in local UI state.',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          ...activities.asMap().entries.map((entry) {
            final index = entry.key;
            final act = entry.value;
            return Padding(
              padding: EdgeInsets.only(
                bottom: index == activities.length - 1 ? 0 : 12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(top: 5),
                    decoration: BoxDecoration(
                      color: act.statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            BaseText(
                              value: act.title,
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            BaseText(
                              value: act.timestampLabel,
                              showTranslation: false,
                              style: regularTextStyle(
                                fontSize: fontSize11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        BaseText(
                          value: act.description,
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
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
}
