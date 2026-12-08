import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'delivery_route_details_screen.dart';
import 'models/admin_delivery_model.dart';
import 'models/admin_delivery_store.dart';
import 'widgets/delivery_route_table.dart';
import 'widgets/delivery_summary_cards.dart';

/// Admin Delivery Monitoring overview for Today's Deliveries and 7-day sample history.
class AdminDeliveriesScreen extends StatefulWidget {
  const AdminDeliveriesScreen({super.key});

  @override
  State<AdminDeliveriesScreen> createState() => _AdminDeliveriesScreenState();
}

class _AdminDeliveriesScreenState extends State<AdminDeliveriesScreen> {
  final TextEditingController _routeSearchController = TextEditingController();
  late final AdminDeliveryStore _store = AdminDeliveryStore();

  @override
  void dispose() {
    _routeSearchController.dispose();
    _store.dispose();
    super.dispose();
  }

  void _openRouteDetails(AdminDeliveryRouteSummary summary) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AdminDeliveryRouteDetailsScreen(
          dateId: _store.selectedDateId,
          routeId: summary.route.id,
          store: _store,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      activeSection: AdminNavSection.deliveries,
      child: ListenableBuilder(
        listenable: _store,
        builder: (context, _) {
          final activeSheet = _store.activeSheet;
          final visibleRoutes = _store.filteredRoutes;
          final allEvents = visibleRoutes
              .expand((r) => r.activities)
              .take(6)
              .toList();

          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final isDesktop = width >= 960;
              final isMobile = width < 640;

              return SingleChildScrollView(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1320),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildHeader(
                          sheet: activeSheet,
                          isMobile: isMobile,
                        ),
                        const SizedBox(height: 16),
                        DeliverySummaryCards(
                          sheet: activeSheet,
                          isMobile: isMobile,
                          isDesktop: isDesktop,
                        ),
                        const SizedBox(height: 16),
                        _buildFilterToolbar(
                          visibleCount: visibleRoutes.length,
                          totalCount: activeSheet.routes.length,
                        ),
                        const SizedBox(height: 16),
                        if (visibleRoutes.isEmpty)
                          _buildEmptyState()
                        else
                          DeliveryRouteTable(
                            routes: visibleRoutes,
                            isDesktop: isDesktop,
                            onOpenRoute: _openRouteDetails,
                          ),
                        const SizedBox(height: 16),
                        _buildOverviewTimeline(allEvents),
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

  Widget _buildHeader({
    required AdminDeliveryDateSheet sheet,
    required bool isMobile,
  }) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 14,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    BaseText(
                      value: "Today's Delivery Monitoring",
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: isMobile ? fontSize20 : fontSize24,
                        color: AppColors.textPrimary,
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
                        value: sheet.isToday ? "TODAY'S DELIVERIES" : 'HISTORY',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize10,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                BaseText(
                  value:
                      'Monitor route-wise delivery progress, stop statuses, and sample proof previews (${sheet.dateLabel}).',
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
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: DropdownButtonFormField<String>(
                  key: ValueKey('admin_delivery_date_${_store.selectedDateId}'),
                  initialValue: _store.selectedDateId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Delivery Date (Today + 7 Days)',
                    prefixIcon: const Icon(
                      Icons.calendar_today_rounded,
                      size: 17,
                      color: AppColors.primary,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  items: _store.allSheets
                      .map(
                        (s) => DropdownMenuItem<String>(
                          value: s.id,
                          child: BaseText(
                            value: s.dateLabel,
                            showTranslation: false,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: regularTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) _store.selectDate(val);
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BaseText(
                          value: '7:00 AM IST Lockout (Demo)',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize11,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        BaseText(
                          value: _store.simulatePost7AmLockout
                              ? 'After cutoff — Delivered disabled'
                              : 'Before cutoff — Demo enabled',
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize10,
                            color: _store.simulatePost7AmLockout
                                ? AppColors.error
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 8),
                    Switch.adaptive(
                      key: const Key('admin_delivery_lockout_demo_switch'),
                      value: _store.simulatePost7AmLockout,
                      activeThumbColor: AppColors.surface,
                      activeTrackColor: AppColors.error,
                      onChanged: _store.toggleSimulatePost7AmLockout,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterToolbar({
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 820;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide)
                Row(
                  children: [
                    Expanded(flex: 5, child: _buildSearchField()),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: _buildFilterDropdown()),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: _buildSortDropdown()),
                  ],
                )
              else ...[
                _buildSearchField(),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _buildFilterDropdown()),
                    const SizedBox(width: 10),
                    Expanded(child: _buildSortDropdown()),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  BaseText(
                    value: 'Showing $visibleCount of $totalCount routes',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (_store.hasRouteFilters)
                    TextButton.icon(
                      key: const Key('admin_delivery_clear_filters'),
                      onPressed: () {
                        _routeSearchController.clear();
                        _store.resetRouteFilters();
                      },
                      icon: const Icon(
                        Icons.filter_alt_off_outlined,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      label: BaseText(
                        value: 'Reset Filters',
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
          );
        },
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      key: const Key('admin_delivery_route_search_field'),
      controller: _routeSearchController,
      onChanged: _store.setRouteSearchQuery,
      style: regularTextStyle(
        fontSize: fontSize13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: 'Search by route name, ID, or rider...',
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 20,
          color: AppColors.textSecondary,
        ),
        suffixIcon: _store.routeSearchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _routeSearchController.clear();
                  _store.setRouteSearchQuery('');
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
    );
  }

  Widget _buildFilterDropdown() {
    return DropdownButtonFormField<AdminDeliveryRouteFilter>(
      key: ValueKey('admin_delivery_filter_${_store.routeFilter.name}'),
      initialValue: _store.routeFilter,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Filter Routes',
        prefixIcon: const Icon(
          Icons.filter_list_rounded,
          size: 18,
          color: AppColors.primary,
        ),
        filled: true,
        fillColor: AppColors.background,
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
      items: AdminDeliveryRouteFilter.values
          .map(
            (filter) => DropdownMenuItem<AdminDeliveryRouteFilter>(
              value: filter,
              child: BaseText(
                value: filter.label,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          )
          .toList(),
      onChanged: (val) {
        if (val != null) _store.setRouteFilter(val);
      },
    );
  }

  Widget _buildSortDropdown() {
    return DropdownButtonFormField<AdminDeliveryRouteSort>(
      key: ValueKey('admin_delivery_sort_${_store.routeSort.name}'),
      initialValue: _store.routeSort,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Sort By',
        prefixIcon: const Icon(
          Icons.swap_vert_rounded,
          size: 18,
          color: AppColors.primary,
        ),
        filled: true,
        fillColor: AppColors.background,
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
      items: AdminDeliveryRouteSort.values
          .map(
            (sort) => DropdownMenuItem<AdminDeliveryRouteSort>(
              value: sort,
              child: BaseText(
                value: sort.label,
                showTranslation: false,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: regularTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          )
          .toList(),
      onChanged: (val) {
        if (val != null) _store.setRouteSort(val);
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.local_shipping_outlined,
            size: 36,
            color: AppColors.primary,
          ),
          const SizedBox(height: 10),
          BaseText(
            value: 'No routes match your filter selection',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () {
              _routeSearchController.clear();
              _store.resetRouteFilters();
            },
            child: BaseText(
              value: 'Reset Filters',
              showTranslation: false,
              style: semiBoldTextStyle(
                fontSize: fontSize13,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTimeline(List<AdminDeliveryRouteActivity> events) {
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
            value: 'Latest Delivery Events (Sample Data)',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize17,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          BaseText(
            value:
                'Illustrative delivery updates across active routes (updates dynamically on local Demo updates).',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          if (events.isEmpty)
            BaseText(
              value: 'No sample events recorded for filtered routes.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.textSecondary,
              ),
            )
          else
            ...events.asMap().entries.map((entry) {
              final index = entry.key;
              final event = entry.value;
              return Container(
                padding: EdgeInsets.only(
                  bottom: index == events.length - 1 ? 0 : 12,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(top: 5),
                      decoration: BoxDecoration(
                        color: event.statusColor,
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
                                value: event.title,
                                showTranslation: false,
                                style: boldTextStyle(
                                  fontSize: fontSize13,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              BaseText(
                                value: event.timestampLabel,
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
                            value: event.description,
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
}
