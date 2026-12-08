import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_offer_model.dart';

/// Responsive search, type/status filter, and sort toolbar for Offers.
class OfferFilterBar extends StatelessWidget {
  const OfferFilterBar({
    super.key,
    required this.searchController,
    required this.searchQuery,
    required this.typeFilter,
    required this.statusFilter,
    required this.sortOption,
    required this.visibleCount,
    required this.totalCount,
    required this.hasActiveFilters,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onTypeFilterChanged,
    required this.onStatusFilterChanged,
    required this.onSortChanged,
    required this.onResetFilters,
  });

  final TextEditingController searchController;
  final String searchQuery;
  final AdminOfferType? typeFilter;
  final AdminOfferStatusFilter statusFilter;
  final AdminOfferSortOption sortOption;
  final int visibleCount;
  final int totalCount;
  final bool hasActiveFilters;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<AdminOfferType?> onTypeFilterChanged;
  final ValueChanged<AdminOfferStatusFilter> onStatusFilterChanged;
  final ValueChanged<AdminOfferSortOption> onSortChanged;
  final VoidCallback onResetFilters;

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
          final isDesktop = constraints.maxWidth >= 900;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isDesktop)
                Row(
                  children: [
                    Expanded(flex: 4, child: _buildSearchField()),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: _buildTypeDropdown()),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: _buildStatusDropdown()),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: _buildSortDropdown()),
                  ],
                )
              else ...[
                _buildSearchField(),
                const SizedBox(height: 10),
                _buildTypeDropdown(),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _buildStatusDropdown()),
                    const SizedBox(width: 10),
                    Expanded(child: _buildSortDropdown()),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  BaseText(
                    value: 'Showing $visibleCount of $totalCount offers',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (hasActiveFilters)
                    TextButton.icon(
                      key: const Key('admin_offer_clear_filters'),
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

  Widget _buildSearchField() {
    return TextField(
      key: const Key('admin_offer_search_field'),
      controller: searchController,
      onChanged: onSearchChanged,
      style: regularTextStyle(
        fontSize: fontSize13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: 'Search by offer name, ID, or code...',
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 20,
          color: AppColors.textSecondary,
        ),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                onPressed: onClearSearch,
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

  Widget _buildTypeDropdown() {
    return DropdownButtonFormField<AdminOfferType?>(
      key: ValueKey('admin_offer_type_filter_${typeFilter?.name}'),
      initialValue: typeFilter,
      isExpanded: true,
      decoration: _dropdownDecoration(
        label: 'Offer Type',
        icon: Icons.category_outlined,
      ),
      items: [
        DropdownMenuItem<AdminOfferType?>(
          value: null,
          child: BaseText(
            value: 'All Offer Types',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        ...AdminOfferType.values.map(
          (type) => DropdownMenuItem<AdminOfferType?>(
            value: type,
            child: BaseText(
              value: type.label,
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
      onChanged: onTypeFilterChanged,
    );
  }

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<AdminOfferStatusFilter>(
      key: ValueKey('admin_offer_status_filter_${statusFilter.name}'),
      initialValue: statusFilter,
      isExpanded: true,
      decoration: _dropdownDecoration(
        label: 'Status',
        icon: Icons.toggle_on_outlined,
      ),
      items: AdminOfferStatusFilter.values
          .map(
            (filter) => DropdownMenuItem<AdminOfferStatusFilter>(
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
    return DropdownButtonFormField<AdminOfferSortOption>(
      key: ValueKey('admin_offer_sort_${sortOption.name}'),
      initialValue: sortOption,
      isExpanded: true,
      decoration: _dropdownDecoration(
        label: 'Sort By',
        icon: Icons.swap_vert_rounded,
      ),
      items: AdminOfferSortOption.values
          .map(
            (option) => DropdownMenuItem<AdminOfferSortOption>(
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
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    );
  }
}
