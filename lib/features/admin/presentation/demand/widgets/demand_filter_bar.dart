import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_demand_model.dart';

/// Responsive filter toolbar with date selection, product search, category, and sort.
class DemandFilterBar extends StatelessWidget {
  const DemandFilterBar({
    super.key,
    required this.snapshots,
    required this.selectedSnapshot,
    required this.searchController,
    required this.searchQuery,
    required this.selectedCategory,
    required this.availableCategories,
    required this.sortOption,
    required this.visibleCount,
    required this.totalCount,
    required this.onSelectSnapshot,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onCategoryChanged,
    required this.onSortChanged,
    required this.onResetFilters,
  });

  final List<AdminDemandSheetSnapshot> snapshots;
  final AdminDemandSheetSnapshot selectedSnapshot;
  final TextEditingController searchController;
  final String searchQuery;
  final String? selectedCategory;
  final List<String> availableCategories;
  final AdminDemandSortOption sortOption;
  final int visibleCount;
  final int totalCount;
  final ValueChanged<String> onSelectSnapshot;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<AdminDemandSortOption> onSortChanged;
  final VoidCallback onResetFilters;

  bool get _hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      selectedCategory != null ||
      sortOption != AdminDemandSortOption.nameAsc;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 940;
          final isTablet = constraints.maxWidth >= 600 && !isDesktop;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isDesktop)
                Row(
                  children: [
                    Expanded(flex: 3, child: _buildDateDropdown()),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: _buildSearchField()),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: _buildCategoryDropdown()),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: _buildSortDropdown()),
                  ],
                )
              else if (isTablet) ...[
                Row(
                  children: [
                    Expanded(child: _buildDateDropdown()),
                    const SizedBox(width: 10),
                    Expanded(child: _buildSearchField()),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _buildCategoryDropdown()),
                    const SizedBox(width: 10),
                    Expanded(child: _buildSortDropdown()),
                  ],
                ),
              ] else ...[
                _buildDateDropdown(),
                const SizedBox(height: 10),
                _buildSearchField(),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _buildCategoryDropdown()),
                    const SizedBox(width: 10),
                    Expanded(child: _buildSortDropdown()),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  BaseText(
                    value:
                        'Showing $visibleCount of $totalCount products for ${selectedSnapshot.fileDateSlug}',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (_hasActiveFilters)
                    TextButton.icon(
                      key: const Key('admin_demand_clear_filters'),
                      onPressed: onResetFilters,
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

  Widget _buildDateDropdown() {
    return DropdownButtonFormField<String>(
      key: ValueKey('admin_demand_date_dropdown_${selectedSnapshot.id}'),
      initialValue: selectedSnapshot.id,
      isExpanded: true,
      decoration: _inputDecoration(
        label: 'Delivery Date Sheet',
        icon: Icons.calendar_today_rounded,
      ),
      items: snapshots.map((snapshot) {
        return DropdownMenuItem<String>(
          value: snapshot.id,
          child: BaseText(
            value: snapshot.dateLabel,
            showTranslation: false,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) onSelectSnapshot(value);
      },
    );
  }

  Widget _buildSearchField() {
    return TextField(
      key: const Key('admin_demand_search_field'),
      controller: searchController,
      onChanged: onSearchChanged,
      style: regularTextStyle(
        fontSize: fontSize13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: 'Search product name...',
        hintStyle: regularTextStyle(
          fontSize: fontSize13,
          color: AppColors.textSecondary,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 20,
          color: AppColors.textSecondary,
        ),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: onClearSearch,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              )
            : null,
        filled: true,
        fillColor: AppColors.background,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String?>(
      key: ValueKey('admin_demand_category_filter_$selectedCategory'),
      initialValue: selectedCategory,
      isExpanded: true,
      decoration: _inputDecoration(
        label: 'Category',
        icon: Icons.category_outlined,
      ),
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: BaseText(
            value: 'All Categories',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        ...availableCategories.map(
          (category) => DropdownMenuItem<String?>(
            value: category,
            child: BaseText(
              value: category,
              showTranslation: false,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
      onChanged: onCategoryChanged,
    );
  }

  Widget _buildSortDropdown() {
    return DropdownButtonFormField<AdminDemandSortOption>(
      key: ValueKey('admin_demand_sort_dropdown_${sortOption.name}'),
      initialValue: sortOption,
      isExpanded: true,
      decoration: _inputDecoration(
        label: 'Sort By',
        icon: Icons.swap_vert_rounded,
      ),
      items: AdminDemandSortOption.values.map((option) {
        return DropdownMenuItem<AdminDemandSortOption>(
          value: option,
          child: BaseText(
            value: option.label,
            showTranslation: false,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) onSortChanged(value);
      },
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, size: 18, color: AppColors.primary),
      labelStyle: regularTextStyle(
        fontSize: fontSize12,
        color: AppColors.textSecondary,
      ),
      filled: true,
      fillColor: AppColors.background,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
    );
  }
}
