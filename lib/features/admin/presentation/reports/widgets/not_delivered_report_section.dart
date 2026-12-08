import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../deliveries/models/admin_delivery_model.dart';
import '../models/admin_report_model.dart';

/// Not-Delivered Report section with search, date/rider/route/reason filters, and CSV export.
class NotDeliveredReportSection extends StatefulWidget {
  const NotDeliveredReportSection({
    super.key,
    required this.dataset,
    required this.isDesktop,
    required this.onExportCsv,
  });

  final AdminReportDataset dataset;
  final bool isDesktop;
  final ValueChanged<List<AdminNotDeliveredReportRow>> onExportCsv;

  @override
  State<NotDeliveredReportSection> createState() =>
      _NotDeliveredReportSectionState();
}

class _NotDeliveredReportSectionState extends State<NotDeliveredReportSection> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _dateFilter;
  String? _riderFilter;
  String? _routeFilter;
  AdminNotDeliveredReason? _reasonFilter;

  @override
  void didUpdateWidget(covariant NotDeliveredReportSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.dataset.fileSlug != widget.dataset.fileSlug) {
      // Clear date filter if period switched and selected date is no longer present.
      final validDates = widget.dataset.notDeliveredRecords
          .map((e) => e.deliveryDate)
          .toSet();
      if (_dateFilter != null && !validDates.contains(_dateFilter)) {
        _dateFilter = null;
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _dateFilter != null ||
      _riderFilter != null ||
      _routeFilter != null ||
      _reasonFilter != null;

  List<AdminNotDeliveredReportRow> get _filteredRows {
    final q = _searchQuery.trim().toLowerCase();
    return widget.dataset.notDeliveredRecords.where((row) {
      if (q.isNotEmpty) {
        final matchesCustomer = row.customerName.toLowerCase().contains(q);
        final matchesAddress = row.deliveryAddress.toLowerCase().contains(q);
        final matchesProduct = row.productAndQty.toLowerCase().contains(q);
        if (!matchesCustomer && !matchesAddress && !matchesProduct) {
          return false;
        }
      }
      if (_dateFilter != null && row.deliveryDate != _dateFilter) return false;
      if (_riderFilter != null && row.riderName != _riderFilter) return false;
      if (_routeFilter != null && row.routeName != _routeFilter) return false;
      if (_reasonFilter != null && row.reason != _reasonFilter) return false;
      return true;
    }).toList();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _dateFilter = null;
      _riderFilter = null;
      _routeFilter = null;
      _reasonFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final allRows = widget.dataset.notDeliveredRecords;
    final rows = _filteredRows;
    final dates = allRows.map((e) => e.deliveryDate).toSet().toList();
    final riders = allRows.map((e) => e.riderName).toSet().toList()..sort();
    final routes = allRows.map((e) => e.routeName).toSet().toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BaseText(
                    value: 'Not-Delivered Report (Fictional Sample Records)',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize18,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  BaseText(
                    value:
                        'Filter missed deliveries by date, rider, route, or reason.',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              AppButton(
                key: const Key('admin_report_export_not_delivered_btn'),
                text: 'Export Not-Delivered CSV',
                leadingIcon: const Icon(
                  Icons.download_rounded,
                  size: 17,
                  color: AppColors.surface,
                ),
                onPressed: rows.isEmpty ? null : () => widget.onExportCsv(rows),
                height: 42,
                borderRadius: 12,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 260),
                    child: TextField(
                      key: const Key('admin_report_nd_search_field'),
                      controller: _searchController,
                      onChanged: (v) => setState(() => _searchQuery = v),
                      style: regularTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Search customer, address, item...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 19),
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
                  _dropdown<String?>(
                    key: ValueKey('nd_date_$_dateFilter'),
                    label: 'Delivery Date',
                    value: _dateFilter,
                    allLabel: 'All Dates',
                    options: dates,
                    optionLabel: (d) => d ?? 'All Dates',
                    onChanged: (val) => setState(() => _dateFilter = val),
                  ),
                  _dropdown<String?>(
                    key: ValueKey('nd_rider_$_riderFilter'),
                    label: 'Rider',
                    value: _riderFilter,
                    allLabel: 'All Riders',
                    options: riders,
                    optionLabel: (r) => r ?? 'All Riders',
                    onChanged: (val) => setState(() => _riderFilter = val),
                  ),
                  _dropdown<String?>(
                    key: ValueKey('nd_route_$_routeFilter'),
                    label: 'Route',
                    value: _routeFilter,
                    allLabel: 'All Routes',
                    options: routes,
                    optionLabel: (r) => r ?? 'All Routes',
                    onChanged: (val) => setState(() => _routeFilter = val),
                  ),
                  _dropdown<AdminNotDeliveredReason?>(
                    key: ValueKey('nd_reason_${_reasonFilter?.name}'),
                    label: 'Reason',
                    value: _reasonFilter,
                    allLabel: 'All Reasons',
                    options: AdminNotDeliveredReason.values,
                    optionLabel: (r) => r?.label ?? 'All Reasons',
                    onChanged: (val) => setState(() => _reasonFilter = val),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  BaseText(
                    value:
                        'Showing ${rows.length} of ${allRows.length} sample exceptions',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (_hasActiveFilters)
                    TextButton.icon(
                      key: const Key('admin_report_nd_reset_filters'),
                      onPressed: _resetFilters,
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
          ),
        ),
        const SizedBox(height: 16),
        if (rows.isEmpty)
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 34,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 10),
                BaseText(
                  value: _hasActiveFilters
                      ? 'No not-delivered records match your filters'
                      : 'No not-delivered exceptions in this period',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize15,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (_hasActiveFilters) ...[
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _resetFilters,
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
              ],
            ),
          )
        else if (!widget.isDesktop)
          Column(
            children: rows.map((row) {
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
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
                            value: row.customerName,
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize14,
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
                            color: AppColors.notDelivered.withValues(
                              alpha: 0.12,
                            ),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: BaseText(
                            value: row.reason.label,
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize11,
                              color: AppColors.notDelivered,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    BaseText(
                      value: row.deliveryAddress,
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    BaseText(
                      value:
                          '${row.productAndQty} • ${row.deliveryDate}',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    BaseText(
                      value: '${row.riderName} • ${row.routeName}',
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 1080),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        color: AppColors.background,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            SizedBox(width: 150, child: _header('Customer')),
                            SizedBox(
                              width: 240,
                              child: _header('Delivery Address'),
                            ),
                            SizedBox(width: 130, child: _header('Rider')),
                            SizedBox(width: 190, child: _header('Route')),
                            SizedBox(width: 170, child: _header('Product & Qty')),
                            SizedBox(width: 110, child: _header('Date')),
                            SizedBox(width: 160, child: _header('Reason')),
                          ],
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      ...rows.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final row = entry.value;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            border: idx == rows.length - 1
                                ? null
                                : const Border(
                                    bottom: BorderSide(color: AppColors.border),
                                  ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 150,
                                child: BaseText(
                                  value: row.customerName,
                                  showTranslation: false,
                                  style: boldTextStyle(
                                    fontSize: fontSize13,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 240,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: BaseText(
                                    value: row.deliveryAddress,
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
                              SizedBox(
                                width: 130,
                                child: BaseText(
                                  value: row.riderName,
                                  showTranslation: false,
                                  style: mediumTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 190,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: BaseText(
                                    value: row.routeName,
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
                              SizedBox(
                                width: 170,
                                child: BaseText(
                                  value: row.productAndQty,
                                  showTranslation: false,
                                  style: semiBoldTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 110,
                                child: BaseText(
                                  value: row.deliveryDate,
                                  showTranslation: false,
                                  style: regularTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 160,
                                child: BaseText(
                                  value: row.reason.label,
                                  showTranslation: false,
                                  style: boldTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.notDelivered,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _dropdown<T>({
    required Key key,
    required String label,
    required T value,
    required String allLabel,
    required List<T> options,
    required String Function(T item) optionLabel,
    required ValueChanged<T?> onChanged,
  }) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 200),
      child: DropdownButtonFormField<T>(
        key: key,
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: AppColors.background,
          isDense: true,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
        ),
        items: [
          DropdownMenuItem<T>(
            value: null,
            child: BaseText(
              value: allLabel,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          ...options.map(
            (opt) => DropdownMenuItem<T>(
              value: opt,
              child: BaseText(
                value: optionLabel(opt),
                showTranslation: false,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
        onChanged: onChanged,
      ),
    );
  }

  Widget _header(String text) {
    return BaseText(
      value: text,
      showTranslation: false,
      style: boldTextStyle(
        fontSize: fontSize12,
        color: AppColors.textSecondary,
      ),
    );
  }
}
