import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'data/dummy_admin_reports_data.dart';
import 'models/admin_report_model.dart';
import 'utils/report_csv_exporter.dart';
import 'widgets/delivery_performance_section.dart';
import 'widgets/not_delivered_report_section.dart';
import 'widgets/product_demand_report_section.dart';
import 'widgets/report_date_filter_bar.dart';
import 'widgets/report_overview_cards.dart';
import 'widgets/revenue_report_section.dart';

/// Admin Module 9 — Reports & Analytics overview with date filters, charts, tables, and CSV export.
class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  AdminReportDatePreset _datePreset = AdminReportDatePreset.last7Days;
  DateTimeRange? _customRange;
  AdminReportTab _activeTab = AdminReportTab.revenue;

  late AdminReportDataset _dataset = DummyAdminReportsData.buildForSelection(
    preset: _datePreset,
  );

  void _updateSelection({
    required AdminReportDatePreset preset,
    DateTimeRange? customRange,
  }) {
    setState(() {
      _datePreset = preset;
      _customRange = customRange;
      _dataset = DummyAdminReportsData.buildForSelection(
        preset: preset,
        customRange: customRange,
      );
    });
  }

  Future<void> _pickCustomDateRange() async {
    final anchor = DummyAdminReportsData.sampleAnchorDate;
    final initialRange =
        _customRange ??
        DateTimeRange(
          start: anchor.subtract(const Duration(days: 4)),
          end: anchor,
        );

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2027, 12, 31),
      initialDateRange: initialRange,
      helpText: 'Select Custom Report Date Range (Sample Data)',
    );
    if (picked == null) return;

    _updateSelection(
      preset: AdminReportDatePreset.customRange,
      customRange: picked,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      activeSection: AdminNavSection.reports,
      child: LayoutBuilder(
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
                    _buildHeader(isMobile: isMobile),
                    const SizedBox(height: 16),
                    ReportDateFilterBar(
                      activePreset: _datePreset,
                      periodLabel: _dataset.periodLabel,
                      onSelectPreset: (preset) =>
                          _updateSelection(preset: preset),
                      onPickCustomRange: _pickCustomDateRange,
                    ),
                    const SizedBox(height: 16),
                    ReportOverviewCards(
                      dataset: _dataset,
                      isMobile: isMobile,
                      isDesktop: isDesktop,
                    ),
                    const SizedBox(height: 16),
                    _buildReportTabs(),
                    const SizedBox(height: 16),
                    if (_activeTab == AdminReportTab.revenue)
                      RevenueReportSection(
                        dataset: _dataset,
                        isDesktop: isDesktop,
                        onExportCsv: () => showReportCsvExportDialog(
                          context: context,
                          reportTitle: 'Daily Revenue Report',
                          filename:
                              'worli_dairy_revenue_${_dataset.fileSlug}.csv',
                          csvContent: buildRevenueReportCsv(_dataset),
                        ),
                      )
                    else if (_activeTab == AdminReportTab.delivery)
                      DeliveryPerformanceSection(
                        dataset: _dataset,
                        isDesktop: isDesktop,
                        onExportCsv: () => showReportCsvExportDialog(
                          context: context,
                          reportTitle: 'Delivery Performance Report',
                          filename:
                              'worli_dairy_delivery_perf_${_dataset.fileSlug}.csv',
                          csvContent:
                              buildDeliveryPerformanceReportCsv(_dataset),
                        ),
                      )
                    else if (_activeTab == AdminReportTab.demand)
                      ProductDemandReportSection(
                        dataset: _dataset,
                        isDesktop: isDesktop,
                        onExportCsv: (rows) => showReportCsvExportDialog(
                          context: context,
                          reportTitle: 'Product Demand Report',
                          filename:
                              'worli_dairy_product_demand_${_dataset.fileSlug}.csv',
                          csvContent:
                              buildProductDemandReportCsv(_dataset, rows),
                        ),
                      )
                    else
                      NotDeliveredReportSection(
                        dataset: _dataset,
                        isDesktop: isDesktop,
                        onExportCsv: (rows) => showReportCsvExportDialog(
                          context: context,
                          reportTitle: 'Not-Delivered Report',
                          filename:
                              'worli_dairy_not_delivered_${_dataset.fileSlug}.csv',
                          csvContent: buildNotDeliveredReportCsv(rows),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader({required bool isMobile}) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Reports & Analytics',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: isMobile ? fontSize20 : fontSize24,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value:
                      'Inspect sample revenue trends, delivery performance, product demand comparisons, and not-delivered reports.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(999),
            ),
            child: BaseText(
              value: 'SAMPLE ANALYTICS ONLY',
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize10,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportTabs() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: AdminReportTab.values.map((tab) {
          final isSelected = tab == _activeTab;
          return ChoiceChip(
            key: Key('admin_report_tab_${tab.name}'),
            label: BaseText(
              value: tab.label,
              showTranslation: false,
              style: boldTextStyle(
                fontSize: fontSize13,
                color: isSelected ? AppColors.surface : AppColors.textPrimary,
              ),
            ),
            selected: isSelected,
            selectedColor: AppColors.primary,
            backgroundColor: AppColors.background,
            side: BorderSide(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            onSelected: (_) => setState(() => _activeTab = tab),
          );
        }).toList(),
      ),
    );
  }
}
