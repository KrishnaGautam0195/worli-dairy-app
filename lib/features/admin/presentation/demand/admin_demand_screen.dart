import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'data/dummy_demand_data.dart';
import 'demand_details_screen.dart';
import 'models/admin_demand_model.dart';
import 'widgets/demand_empty_state.dart';
import 'widgets/demand_filter_bar.dart';
import 'widgets/demand_lock_banner.dart';
import 'widgets/demand_packing_summary.dart';
import 'widgets/demand_product_table.dart';
import 'widgets/demand_source_breakdown.dart';
import 'widgets/demand_status_badge.dart';
import 'widgets/demand_summary_cards.dart';

/// Admin Demand Management screen for procurement, source breakdown, and packing review.
class AdminDemandScreen extends StatefulWidget {
  const AdminDemandScreen({super.key});

  @override
  State<AdminDemandScreen> createState() => _AdminDemandScreenState();
}

class _AdminDemandScreenState extends State<AdminDemandScreen> {
  final TextEditingController _searchController = TextEditingController();

  late final List<AdminDemandSheetSnapshot> _snapshots =
      DummyDemandData.createInitialSnapshots();
  late String _selectedSnapshotId = _snapshots.first.id;

  String _searchQuery = '';
  String? _selectedCategory;
  AdminDemandSortOption _sortOption = AdminDemandSortOption.nameAsc;
  String _lastRefreshedLabel = 'Preview synced with local dummy data';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _selectedIndex =>
      _snapshots.indexWhere((sheet) => sheet.id == _selectedSnapshotId);

  AdminDemandSheetSnapshot get _activeSheet =>
      _snapshots[_selectedIndex == -1 ? 0 : _selectedIndex];

  List<String> get _availableCategories {
    return _activeSheet.items
        .map((item) => item.category)
        .toSet()
        .toList()
      ..sort();
  }

  List<AdminDemandProductItem> get _filteredItems {
    final normalizedQuery = _searchQuery.trim().toLowerCase();

    final list = _activeSheet.items.where((item) {
      if (normalizedQuery.isNotEmpty &&
          !item.productName.toLowerCase().contains(normalizedQuery)) {
        return false;
      }
      if (_selectedCategory != null && item.category != _selectedCategory) {
        return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      switch (_sortOption) {
        case AdminDemandSortOption.nameAsc:
          return a.productName.toLowerCase().compareTo(
            b.productName.toLowerCase(),
          );
        case AdminDemandSortOption.nameDesc:
          return b.productName.toLowerCase().compareTo(
            a.productName.toLowerCase(),
          );
        case AdminDemandSortOption.quantityHighLow:
          return b.finalQuantity.compareTo(a.finalQuantity);
        case AdminDemandSortOption.quantityLowHigh:
          return a.finalQuantity.compareTo(b.finalQuantity);
      }
    });

    return list;
  }

  void _showMessage(String message, {bool isError = false}) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.error : AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _handleRefreshPreview() {
    setState(() {
      _lastRefreshedLabel =
          'Local UI preview refreshed (${_activeSheet.fileDateSlug})';
    });
    _showMessage('Refreshed local dummy preview for ${_activeSheet.dateLabel}.');
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _selectedCategory = null;
      _sortOption = AdminDemandSortOption.nameAsc;
    });
  }

  Future<void> _confirmLockDemoSheet() async {
    if (_activeSheet.status == AdminDemandStatus.locked) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('admin_demand_lock_confirm_dialog'),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: BaseText(
          value: 'Lock Demand Sheet (Local Demo)',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize18,
            color: AppColors.textPrimary,
          ),
        ),
        content: BaseText(
          value:
              'Simulate locking "${_activeSheet.dateLabel}" after the 8:00 PM IST cutoff? Quantity adjustment controls will be disabled in this local preview. Real server-side IST locking is handled by backend.',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize13,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
            key: const Key('admin_demand_lock_cancel_button'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: BaseText(
              value: 'Cancel',
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          AppButton(
            key: const Key('admin_demand_lock_confirm_button'),
            text: 'Lock Sheet',
            width: 124,
            height: 40,
            borderRadius: 12,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;
    final idx = _selectedIndex;
    if (idx == -1) return;

    setState(() {
      _snapshots[idx] = _snapshots[idx].copyWith(
        status: AdminDemandStatus.locked,
        lockTimestampIstLabel: '08:00 PM IST (Local UI Demo Lock)',
      );
    });
    _showMessage(
      '${_activeSheet.dateLabel} locked in local UI demo state.',
    );
  }

  Future<void> _openDemoAdjustmentDialog(AdminDemandProductItem item) async {
    if (_activeSheet.status == AdminDemandStatus.locked) {
      _showMessage(
        'Cannot modify demand while sheet is Locked.',
        isError: true,
      );
      return;
    }

    final controller = TextEditingController(
      text: formatDemandNumber(item.adjustmentsQuantity),
    );
    final formKey = GlobalKey<FormState>();

    final newAdjustment = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('admin_demand_adjust_dialog'),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: BaseText(
          value: 'Demo Adjustment — ${item.productName}',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize17,
            color: AppColors.textPrimary,
          ),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BaseText(
                value:
                    'Subscription: ${formatDemandWithUnit(item.subscriptionQuantity, item.unit)} • Add-ons: +${formatDemandWithUnit(item.addOnQuantity, item.unit)}',
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('admin_demand_adjust_input'),
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: true,
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'Adjustments / Skips (${item.unit})',
                  hintText: 'e.g. -5 or 0',
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  final parsed = double.tryParse(value?.trim() ?? '');
                  if (parsed == null) return 'Enter a valid number';
                  if (item.subscriptionQuantity + item.addOnQuantity + parsed <
                      0) {
                    return 'Final demand cannot be negative';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: BaseText(
              value: 'Cancel',
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          AppButton(
            key: const Key('admin_demand_adjust_save_button'),
            text: 'Apply Demo',
            width: 124,
            height: 40,
            borderRadius: 12,
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              Navigator.of(dialogContext).pop(
                double.parse(controller.text.trim()),
              );
            },
          ),
        ],
      ),
    );
    controller.dispose();

    if (!mounted || newAdjustment == null) return;
    final sheetIdx = _selectedIndex;
    if (sheetIdx == -1) return;

    final updatedItems = _snapshots[sheetIdx].items.map((existing) {
      if (existing.id == item.id) {
        return existing.copyWith(adjustmentsQuantity: newAdjustment);
      }
      return existing;
    }).toList();

    setState(() {
      _snapshots[sheetIdx] = _snapshots[sheetIdx].copyWith(items: updatedItems);
    });
    _showMessage(
      'Updated local preview adjustment for ${item.productName}.',
    );
  }

  void _openDetailsScreen(AdminDemandProductItem item) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AdminDemandDetailsScreen(
          sheet: _activeSheet,
          item: item,
        ),
      ),
    );
  }

  Future<void> _openCsvExportDialog(List<AdminDemandProductItem> visibleRows) async {
    final filename = 'worli_dairy_demand_${_activeSheet.fileDateSlug}.csv';
    final csv = buildDemandSheetCsv(sheet: _activeSheet, rows: visibleRows);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        key: const Key('admin_demand_csv_dialog'),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680, maxHeight: 540),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BaseText(
                            value: 'Demand Sheet CSV Preview',
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize18,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          BaseText(
                            value:
                                'Filename: $filename (${visibleRows.length} rows • Demo data)',
                            showTranslation: false,
                            style: regularTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: SingleChildScrollView(
                      child: SelectableText(
                        csv,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: BaseText(
                        value: 'Close',
                        showTranslation: false,
                        style: mediumTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    AppButton(
                      key: const Key('admin_demand_copy_csv_button'),
                      text: 'Copy CSV',
                      leadingIcon: const Icon(
                        Icons.copy_rounded,
                        size: 16,
                        color: AppColors.surface,
                      ),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: csv));
                        if (!dialogContext.mounted) return;
                        Navigator.of(dialogContext).pop();
                        _showMessage('Copied $filename CSV to clipboard.');
                      },
                      height: 42,
                      borderRadius: 12,
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sheet = _activeSheet;
    final visibleItems = _filteredItems;
    final isLocked = sheet.status == AdminDemandStatus.locked;

    return AdminLayout(
      activeSection: AdminNavSection.demand,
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
                    _buildHeader(
                      sheet: sheet,
                      visibleItems: visibleItems,
                      isMobile: isMobile,
                    ),
                    const SizedBox(height: 16),
                    DemandLockBanner(
                      sheet: sheet,
                      onRequestLockDemo: _confirmLockDemoSheet,
                    ),
                    const SizedBox(height: 16),
                    DemandSummaryCards(
                      sheet: sheet,
                      visibleItems: visibleItems,
                      isMobile: isMobile,
                      isDesktop: isDesktop,
                    ),
                    const SizedBox(height: 16),
                    DemandFilterBar(
                      snapshots: _snapshots,
                      selectedSnapshot: sheet,
                      searchController: _searchController,
                      searchQuery: _searchQuery,
                      selectedCategory: _selectedCategory,
                      availableCategories: _availableCategories,
                      sortOption: _sortOption,
                      visibleCount: visibleItems.length,
                      totalCount: sheet.items.length,
                      onSelectSnapshot: (snapshotId) {
                        setState(() {
                          _selectedSnapshotId = snapshotId;
                          _selectedCategory = null;
                        });
                      },
                      onSearchChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                      onClearSearch: () {
                        setState(() {
                          _searchController.clear();
                          _searchQuery = '';
                        });
                      },
                      onCategoryChanged: (category) {
                        setState(() => _selectedCategory = category);
                      },
                      onSortChanged: (option) {
                        setState(() => _sortOption = option);
                      },
                      onResetFilters: _resetFilters,
                    ),
                    const SizedBox(height: 16),
                    if (visibleItems.isEmpty)
                      DemandEmptyState(onResetFilters: _resetFilters)
                    else ...[
                      DemandProductTable(
                        items: visibleItems,
                        isDesktop: isDesktop,
                        isLocked: isLocked,
                        onViewDetails: _openDetailsScreen,
                        onDemoAdjust: _openDemoAdjustmentDialog,
                      ),
                      const SizedBox(height: 16),
                      DemandSourceBreakdown(items: visibleItems),
                      const SizedBox(height: 16),
                      DemandPackingSummary(
                        sheet: sheet,
                        items: visibleItems,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader({
    required AdminDemandSheetSnapshot sheet,
    required List<AdminDemandProductItem> visibleItems,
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
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    BaseText(
                      value: 'Demand Management',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: isMobile ? fontSize20 : fontSize24,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    DemandStatusBadge(status: sheet.status),
                  ],
                ),
                const SizedBox(height: 4),
                BaseText(
                  value:
                      "Review tomorrow's product demand for procurement and packing.",
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                BaseText(
                  value:
                      'Selected Date: ${sheet.dateLabel}  •  $_lastRefreshedLabel',
                  showTranslation: false,
                  style: mediumTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                key: const Key('admin_demand_refresh_button'),
                onPressed: _handleRefreshPreview,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: BaseText(
                  value: 'Refresh Preview',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.primary,
                  ),
                ),
              ),
              AppButton(
                key: const Key('admin_demand_export_csv_button'),
                text: 'Export CSV',
                leadingIcon: const Icon(
                  Icons.download_rounded,
                  size: 18,
                  color: AppColors.surface,
                ),
                onPressed: visibleItems.isEmpty
                    ? null
                    : () => _openCsvExportDialog(visibleItems),
                height: 44,
                borderRadius: 12,
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
