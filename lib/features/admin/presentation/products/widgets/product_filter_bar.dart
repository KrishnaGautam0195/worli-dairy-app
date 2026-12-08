import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_product_model.dart';

/// Responsive search, category/status filter, and sort controls for products.
class ProductFilterBar extends StatelessWidget {
  const ProductFilterBar({
    super.key,
    required this.searchController,
    required this.searchQuery,
    required this.selectedCategory,
    required this.statusFilter,
    required this.sortOption,
    required this.availableCategories,
    required this.visibleCount,
    required this.totalCount,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onCategoryChanged,
    required this.onStatusFilterChanged,
    required this.onSortChanged,
    required this.onResetAll,
  });

  final TextEditingController searchController;
  final String searchQuery;
  final String? selectedCategory;
  final AdminProductStatusFilter statusFilter;
  final AdminProductSortOption sortOption;
  final List<String> availableCategories;
  final int visibleCount;
  final int totalCount;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<AdminProductStatusFilter> onStatusFilterChanged;
  final ValueChanged<AdminProductSortOption> onSortChanged;
  final VoidCallback onResetAll;

  bool get _hasFilters =>
      searchQuery.trim().isNotEmpty ||
      selectedCategory != null ||
      statusFilter != AdminProductStatusFilter.all ||
      sortOption != AdminProductSortOption.nameAsc;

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
          final isDesktop = constraints.maxWidth >= 880;
          final isTablet = constraints.maxWidth >= 560 && !isDesktop;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isDesktop)
                Row(
                  children: [
                    Expanded(flex: 4, child: _buildSearchField()),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: _buildCategoryDropdown()),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: _buildStatusDropdown()),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: _buildSortDropdown()),
                  ],
                )
              else ...[
                _buildSearchField(),
                const SizedBox(height: 12),
                if (isTablet)
                  Row(
                    children: [
                      Expanded(child: _buildCategoryDropdown()),
                      const SizedBox(width: 10),
                      Expanded(child: _buildStatusDropdown()),
                      const SizedBox(width: 10),
                      Expanded(child: _buildSortDropdown()),
                    ],
                  )
                else ...[
                  _buildCategoryDropdown(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _buildStatusDropdown()),
                      const SizedBox(width: 10),
                      Expanded(child: _buildSortDropdown()),
                    ],
                  ),
                ],
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  BaseText(
                    value: 'Showing $visibleCount of $totalCount products',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (_hasFilters)
                    TextButton.icon(
                      key: const Key('admin_product_clear_filters'),
                      onPressed: onResetAll,
                      icon: const Icon(
                        Icons.filter_alt_off_outlined,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      label: BaseText(
                        value: 'Clear Filters',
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
      key: const Key('admin_product_search_field'),
      controller: searchController,
      onChanged: onSearchChanged,
      style: regularTextStyle(
        fontSize: fontSize13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: 'Search products by name...',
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
      key: ValueKey('admin_product_category_filter_$selectedCategory'),
      initialValue: selectedCategory,
      isExpanded: true,
      decoration: _dropdownDecoration(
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

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<AdminProductStatusFilter>(
      key: ValueKey('admin_product_status_filter_${statusFilter.name}'),
      initialValue: statusFilter,
      isExpanded: true,
      decoration: _dropdownDecoration(
        label: 'Status',
        icon: Icons.toggle_on_outlined,
      ),
      items: AdminProductStatusFilter.values
          .map(
            (filter) => DropdownMenuItem<AdminProductStatusFilter>(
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
      onChanged: (value) {
        if (value != null) onStatusFilterChanged(value);
      },
    );
  }

  Widget _buildSortDropdown() {
    return DropdownButtonFormField<AdminProductSortOption>(
      key: ValueKey('admin_product_sort_dropdown_${sortOption.name}'),
      initialValue: sortOption,
      isExpanded: true,
      decoration: _dropdownDecoration(
        label: 'Sort By',
        icon: Icons.swap_vert_rounded,
      ),
      items: AdminProductSortOption.values
          .map(
            (option) => DropdownMenuItem<AdminProductSortOption>(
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
            ),
          )
          .toList(),
      onChanged: (value) {
        if (value != null) onSortChanged(value);
      },
    );
  }

  InputDecoration _dropdownDecoration({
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
