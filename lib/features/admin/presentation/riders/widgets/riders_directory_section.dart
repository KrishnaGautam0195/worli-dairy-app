import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_rider_route_model.dart';
import '../models/admin_rider_route_store.dart';
import 'rider_status_badge.dart';

/// Riders directory tab showing search, filters, sorting, and desktop/mobile views.
class RidersDirectorySection extends StatelessWidget {
  const RidersDirectorySection({
    super.key,
    required this.store,
    required this.searchController,
    required this.isDesktop,
    required this.onViewDetails,
    required this.onEditRider,
    required this.onToggleStatus,
  });

  final AdminRiderRouteStore store;
  final TextEditingController searchController;
  final bool isDesktop;
  final ValueChanged<AdminRiderModel> onViewDetails;
  final ValueChanged<AdminRiderModel> onEditRider;
  final ValueChanged<AdminRiderModel> onToggleStatus;

  @override
  Widget build(BuildContext context) {
    final visibleRiders = store.filteredRiders;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildFilterBar(visibleCount: visibleRiders.length),
        const SizedBox(height: 16),
        if (visibleRiders.isEmpty)
          _buildEmptyState()
        else if (isDesktop)
          _buildDesktopTable(visibleRiders)
        else
          Column(
            children: visibleRiders
                .map(
                  (rider) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildMobileCard(rider),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  Widget _buildFilterBar({required int visibleCount}) {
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
                    Expanded(flex: 3, child: _buildStatusDropdown()),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: _buildSortDropdown()),
                  ],
                )
              else ...[
                _buildSearchField(),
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
                    value:
                        'Showing $visibleCount of ${store.allRiders.length} riders',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (store.hasActiveRiderFilters)
                    TextButton.icon(
                      key: const Key('admin_rider_clear_filters'),
                      onPressed: () {
                        searchController.clear();
                        store.resetRiderFilters();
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
      key: const Key('admin_rider_search_field'),
      controller: searchController,
      onChanged: store.setRiderSearchQuery,
      style: regularTextStyle(
        fontSize: fontSize13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: 'Search by rider name, ID, or phone...',
        hintStyle: regularTextStyle(
          fontSize: fontSize13,
          color: AppColors.textSecondary,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 20,
          color: AppColors.textSecondary,
        ),
        suffixIcon: store.riderSearchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  searchController.clear();
                  store.setRiderSearchQuery('');
                },
                icon: const Icon(Icons.close_rounded, size: 18),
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

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<AdminRiderStatusFilter>(
      key: ValueKey(
        'admin_rider_status_filter_${store.riderStatusFilter.name}',
      ),
      initialValue: store.riderStatusFilter,
      isExpanded: true,
      decoration: _dropdownDecoration(
        label: 'Status',
        icon: Icons.toggle_on_outlined,
      ),
      items: AdminRiderStatusFilter.values
          .map(
            (filter) => DropdownMenuItem<AdminRiderStatusFilter>(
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
        if (value != null) store.setRiderStatusFilter(value);
      },
    );
  }

  Widget _buildSortDropdown() {
    return DropdownButtonFormField<AdminRiderSortOption>(
      key: ValueKey('admin_rider_sort_${store.riderSortOption.name}'),
      initialValue: store.riderSortOption,
      isExpanded: true,
      decoration: _dropdownDecoration(
        label: 'Sort By',
        icon: Icons.swap_vert_rounded,
      ),
      items: AdminRiderSortOption.values
          .map(
            (option) => DropdownMenuItem<AdminRiderSortOption>(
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
        if (value != null) store.setRiderSortOption(value);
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

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.delivery_dining_outlined,
            size: 36,
            color: AppColors.primary,
          ),
          const SizedBox(height: 12),
          BaseText(
            value: 'No riders match your filters',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize16,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          OutlinedButton(
            onPressed: () {
              searchController.clear();
              store.resetRiderFilters();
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

  Widget _buildDesktopTable(List<AdminRiderModel> riders) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tableWidth = constraints.maxWidth < 980
              ? 980.0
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
                          SizedBox(width: 118, child: _header('Rider ID')),
                          Expanded(flex: 3, child: _header('Rider Name')),
                          SizedBox(width: 152, child: _header('Phone Number')),
                          Expanded(flex: 2, child: _header('Assigned Area')),
                          SizedBox(
                            width: 140,
                            child: _header('Assigned Customers'),
                          ),
                          SizedBox(width: 108, child: _header('Status')),
                          SizedBox(
                            width: 162,
                            child: _header('Actions', alignEnd: true),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    ...riders.asMap().entries.map((entry) {
                      final index = entry.key;
                      final rider = entry.value;
                      final assignedCount = store.assignedCustomerCountForRider(
                        rider.id,
                      );

                      return InkWell(
                        key: Key('admin_rider_row_${rider.id}'),
                        onTap: () => onViewDetails(rider),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            border: index == riders.length - 1
                                ? null
                                : const Border(
                                    bottom: BorderSide(color: AppColors.border),
                                  ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 118,
                                child: BaseText(
                                  value: rider.id,
                                  showTranslation: false,
                                  style: semiBoldTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    BaseText(
                                      value: rider.name,
                                      showTranslation: false,
                                      style: boldTextStyle(
                                        fontSize: fontSize14,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    if (rider.email != null)
                                      BaseText(
                                        value: rider.email!,
                                        showTranslation: false,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: regularTextStyle(
                                          fontSize: fontSize11,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 152,
                                child: BaseText(
                                  value: rider.phone,
                                  showTranslation: false,
                                  style: regularTextStyle(
                                    fontSize: fontSize13,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: BaseText(
                                  value: rider.assignedArea,
                                  showTranslation: false,
                                  style: mediumTextStyle(
                                    fontSize: fontSize13,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 140,
                                child: BaseText(
                                  value: '$assignedCount customers',
                                  showTranslation: false,
                                  style: semiBoldTextStyle(
                                    fontSize: fontSize13,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 108,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: RiderRouteStatusPill(
                                    label: rider.status.label,
                                    isPositive: rider.isActive,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 162,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      key: Key(
                                        'admin_rider_details_${rider.id}',
                                      ),
                                      tooltip: 'View rider details',
                                      onPressed: () => onViewDetails(rider),
                                      icon: const Icon(
                                        Icons.visibility_outlined,
                                        size: 19,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    IconButton(
                                      key: Key('admin_rider_edit_${rider.id}'),
                                      tooltip: 'Edit rider',
                                      onPressed: () => onEditRider(rider),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 19,
                                        color: AppColors.info,
                                      ),
                                    ),
                                    Switch.adaptive(
                                      key: Key(
                                        'admin_rider_toggle_${rider.id}',
                                      ),
                                      value: rider.isActive,
                                      activeThumbColor: AppColors.surface,
                                      activeTrackColor: AppColors.primary,
                                      onChanged: (_) => onToggleStatus(rider),
                                    ),
                                  ],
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

  Widget _buildMobileCard(AdminRiderModel rider) {
    final assignedCount = store.assignedCustomerCountForRider(rider.id);

    return InkWell(
      key: Key('admin_rider_card_${rider.id}'),
      onTap: () => onViewDetails(rider),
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: rider.name,
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      BaseText(
                        value: '${rider.id} • ${rider.phone}',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                RiderRouteStatusPill(
                  label: rider.status.label,
                  isPositive: rider.isActive,
                ),
              ],
            ),
            const SizedBox(height: 10),
            BaseText(
              value:
                  'Area: ${rider.assignedArea} • $assignedCount assigned customers',
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize12,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () => onViewDetails(rider),
                  child: BaseText(
                    value: 'Details',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: () => onEditRider(rider),
                  child: BaseText(
                    value: 'Edit',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Switch.adaptive(
                  value: rider.isActive,
                  activeThumbColor: AppColors.surface,
                  activeTrackColor: AppColors.primary,
                  onChanged: (_) => onToggleStatus(rider),
                ),
              ],
            ),
          ],
        ),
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
