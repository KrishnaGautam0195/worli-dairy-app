import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_customer_model.dart';

/// Responsive search, filter chips/dropdown, and sorting bar for Customers.
class CustomerFilterBar extends StatelessWidget {
  const CustomerFilterBar({
    super.key,
    required this.searchController,
    required this.searchQuery,
    required this.activeFilter,
    required this.sortOption,
    required this.visibleCount,
    required this.totalCount,
    required this.hasAnyActiveControls,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onFilterChanged,
    required this.onSortChanged,
    required this.onResetAll,
  });

  final TextEditingController searchController;
  final String searchQuery;
  final AdminCustomerFilter activeFilter;
  final AdminCustomerSortOption sortOption;
  final int visibleCount;
  final int totalCount;
  final bool hasAnyActiveControls;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<AdminCustomerFilter> onFilterChanged;
  final ValueChanged<AdminCustomerSortOption> onSortChanged;
  final VoidCallback onResetAll;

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

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isDesktop)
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
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, inner) {
                    if (inner.maxWidth >= 520) {
                      return Row(
                        children: [
                          Expanded(child: _buildFilterDropdown()),
                          const SizedBox(width: 10),
                          Expanded(child: _buildSortDropdown()),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        _buildFilterDropdown(),
                        const SizedBox(height: 10),
                        _buildSortDropdown(),
                      ],
                    );
                  },
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: AdminCustomerFilter.values.map((filter) {
                  final selected = filter == activeFilter;
                  return ChoiceChip(
                    key: Key('admin_customer_filter_chip_${filter.name}'),
                    label: BaseText(
                      value: filter.label,
                      showTranslation: false,
                      style: mediumTextStyle(
                        fontSize: fontSize12,
                        color: selected
                            ? AppColors.surface
                            : AppColors.textPrimary,
                      ),
                    ),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.background,
                    side: BorderSide(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                    onSelected: (_) => onFilterChanged(filter),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  BaseText(
                    value: 'Showing $visibleCount of $totalCount customers',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (hasAnyActiveControls)
                    TextButton.icon(
                      key: const Key('admin_customer_clear_filters'),
                      onPressed: onResetAll,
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
      key: const Key('admin_customer_search_field'),
      controller: searchController,
      onChanged: onSearchChanged,
      style: regularTextStyle(
        fontSize: fontSize13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: 'Search by name, Customer ID, or phone...',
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

  Widget _buildFilterDropdown() {
    return DropdownButtonFormField<AdminCustomerFilter>(
      key: ValueKey('admin_customer_filter_dropdown_${activeFilter.name}'),
      initialValue: activeFilter,
      isExpanded: true,
      decoration: _dropdownDecoration(
        label: 'Filter',
        icon: Icons.filter_list_rounded,
      ),
      items: AdminCustomerFilter.values
          .map(
            (filter) => DropdownMenuItem<AdminCustomerFilter>(
              value: filter,
              child: BaseText(
                value: filter.label,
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
        if (value != null) onFilterChanged(value);
      },
    );
  }

  Widget _buildSortDropdown() {
    return DropdownButtonFormField<AdminCustomerSortOption>(
      key: ValueKey('admin_customer_sort_dropdown_${sortOption.name}'),
      initialValue: sortOption,
      isExpanded: true,
      decoration: _dropdownDecoration(
        label: 'Sort By',
        icon: Icons.swap_vert_rounded,
      ),
      items: AdminCustomerSortOption.values
          .map(
            (option) => DropdownMenuItem<AdminCustomerSortOption>(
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
