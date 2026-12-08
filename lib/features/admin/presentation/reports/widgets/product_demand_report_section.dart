import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_report_model.dart';
import 'report_charts.dart';

/// Product Demand Report showing unit-aware comparisons, top items, and CSV export.
class ProductDemandReportSection extends StatefulWidget {
  const ProductDemandReportSection({
    super.key,
    required this.dataset,
    required this.isDesktop,
    required this.onExportCsv,
  });

  final AdminReportDataset dataset;
  final bool isDesktop;
  final ValueChanged<List<AdminProductDemandReportRow>> onExportCsv;

  @override
  State<ProductDemandReportSection> createState() =>
      _ProductDemandReportSectionState();
}

class _ProductDemandReportSectionState
    extends State<ProductDemandReportSection> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _unitFilter;
  AdminProductReportSort _sortOption = AdminProductReportSort.quantityHighLow;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<AdminProductDemandReportRow> get _filteredRows {
    final q = _searchQuery.trim().toLowerCase();
    final list = widget.dataset.productDemand.where((row) {
      if (q.isNotEmpty && !row.productName.toLowerCase().contains(q)) {
        return false;
      }
      if (_unitFilter != null && row.unit != _unitFilter) {
        return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      switch (_sortOption) {
        case AdminProductReportSort.quantityHighLow:
          return b.quantityDemanded.compareTo(a.quantityDemanded);
        case AdminProductReportSort.quantityLowHigh:
          return a.quantityDemanded.compareTo(b.quantityDemanded);
        case AdminProductReportSort.nameAsc:
          return a.productName.toLowerCase().compareTo(
            b.productName.toLowerCase(),
          );
      }
    });
    return list;
  }

  /// Finds the single highest-demand product per distinct unit (`L`, `kg`, `pcs`).
  List<AdminProductDemandReportRow> get _highestDemandPerUnit {
    final topByUnit = <String, AdminProductDemandReportRow>{};
    for (final row in widget.dataset.productDemand) {
      final current = topByUnit[row.unit];
      if (current == null || row.quantityDemanded > current.quantityDemanded) {
        topByUnit[row.unit] = row;
      }
    }
    return topByUnit.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _filteredRows;
    final units = widget.dataset.productDemand
        .map((r) => r.unit)
        .toSet()
        .toList();
    final topHighlights = _highestDemandPerUnit;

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: 'Product Demand Report (Sample Data)',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize18,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      BaseText(
                        value:
                            'Product-wise demand quantities scaled cleanly with preserved measurement units.',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  AppButton(
                    key: const Key('admin_report_export_demand_btn'),
                    text: 'Export Demand CSV',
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
              const SizedBox(height: 14),
              BaseText(
                value: 'Highest-Demand Products (Grouped by Unit)',
                showTranslation: false,
                style: boldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: topHighlights.map((top) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BaseText(
                          value: 'Top ${top.unit} Product',
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        BaseText(
                          value:
                              '${top.productName} — ${formatReportNumber(top.quantityDemanded)} ${top.unit}',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize14,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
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
          child: Wrap(
            spacing: 12,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: TextField(
                  key: const Key('admin_report_demand_search_field'),
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Search product name...',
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
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: DropdownButtonFormField<String?>(
                  key: ValueKey('admin_report_demand_unit_$_unitFilter'),
                  initialValue: _unitFilter,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Unit Filter',
                    filled: true,
                    fillColor: AppColors.background,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: BaseText(
                        value: 'All Units',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    ...units.map(
                      (u) => DropdownMenuItem<String?>(
                        value: u,
                        child: BaseText(
                          value: u,
                          showTranslation: false,
                          style: regularTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                  onChanged: (val) => setState(() => _unitFilter = val),
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 230),
                child: DropdownButtonFormField<AdminProductReportSort>(
                  key: ValueKey('admin_report_demand_sort_${_sortOption.name}'),
                  initialValue: _sortOption,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: 'Sort By',
                    filled: true,
                    fillColor: AppColors.background,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                  items: AdminProductReportSort.values
                      .map(
                        (s) => DropdownMenuItem<AdminProductReportSort>(
                          value: s,
                          child: BaseText(
                            value: s.label,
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
                    if (val != null) setState(() => _sortOption = val);
                  },
                ),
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
                BaseText(
                  value: 'No products match your search or unit filter.',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _searchController.clear();
                      _searchQuery = '';
                      _unitFilter = null;
                    });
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
          )
        else ...[
          ReportHorizontalDemandChart(
            title: 'Product-Wise Demand Comparison Chart',
            subtitle:
                'Bar lengths compare products within matching units (L, kg, pcs kept distinct)',
            items: rows.map((row) {
              return ReportHorizontalBarItem(
                label: '${row.productName} (${row.category})',
                valueLabel:
                    '${formatReportNumber(row.quantityDemanded)} ${row.unit}',
                numericValue: row.quantityDemanded,
                groupUnit: row.unit,
                barColor: row.unit == 'L'
                    ? AppColors.primary
                    : row.unit == 'kg'
                    ? AppColors.delivered
                    : AppColors.info,
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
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
                  constraints: BoxConstraints(
                    minWidth: widget.isDesktop ? 900 : 680,
                  ),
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
                            SizedBox(width: 220, child: _header('Product Name')),
                            SizedBox(width: 170, child: _header('Category')),
                            SizedBox(width: 90, child: _header('Unit')),
                            SizedBox(
                              width: 160,
                              child: _header('Quantity Demanded', alignEnd: true),
                            ),
                            SizedBox(
                              width: 150,
                              child: _header('Sample Orders', alignEnd: true),
                            ),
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
                                width: 220,
                                child: BaseText(
                                  value: row.productName,
                                  showTranslation: false,
                                  style: boldTextStyle(
                                    fontSize: fontSize13,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 170,
                                child: BaseText(
                                  value: row.category,
                                  showTranslation: false,
                                  style: regularTextStyle(
                                    fontSize: fontSize13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 90,
                                child: BaseText(
                                  value: row.unit,
                                  showTranslation: false,
                                  style: boldTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 160,
                                child: BaseText(
                                  value:
                                      '${formatReportNumber(row.quantityDemanded)} ${row.unit}',
                                  showTranslation: false,
                                  textAlign: TextAlign.right,
                                  style: boldTextStyle(
                                    fontSize: fontSize13,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 150,
                                child: BaseText(
                                  value: '${row.sampleOrderCount}',
                                  showTranslation: false,
                                  textAlign: TextAlign.right,
                                  style: mediumTextStyle(
                                    fontSize: fontSize13,
                                    color: AppColors.textSecondary,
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
      ],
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
