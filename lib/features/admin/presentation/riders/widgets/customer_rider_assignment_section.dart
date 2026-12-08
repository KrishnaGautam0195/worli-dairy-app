import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../customers/models/admin_customer_model.dart';
import '../models/admin_rider_route_model.dart';
import '../models/admin_rider_route_store.dart';
import 'rider_status_badge.dart';

/// Admin Customer-to-Rider assignment workflow supporting single/multi-select.
class CustomerRiderAssignmentSection extends StatefulWidget {
  const CustomerRiderAssignmentSection({
    super.key,
    required this.store,
    required this.searchController,
    required this.isDesktop,
    required this.onShowFeedback,
  });

  final AdminRiderRouteStore store;
  final TextEditingController searchController;
  final bool isDesktop;
  final ValueChanged<String> onShowFeedback;

  @override
  State<CustomerRiderAssignmentSection> createState() =>
      _CustomerRiderAssignmentSectionState();
}

class _CustomerRiderAssignmentSectionState
    extends State<CustomerRiderAssignmentSection> {
  final Set<String> _selectedCustomerIds = <String>{};
  String? _targetActiveRiderId;

  AdminRiderRouteStore get _store => widget.store;

  @override
  Widget build(BuildContext context) {
    final visibleCustomers = _store.filteredAssignmentCustomers;
    final activeRiders = _store.activeRiders;

    // Ensure selected target rider stays valid & active.
    if (_targetActiveRiderId != null &&
        !activeRiders.any((r) => r.id == _targetActiveRiderId)) {
      _targetActiveRiderId = null;
    }
    _targetActiveRiderId ??= activeRiders.isNotEmpty
        ? activeRiders.first.id
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildFilterToolbar(visibleCustomers: visibleCustomers),
        const SizedBox(height: 14),
        _buildBulkAssignmentBar(activeRiders: activeRiders),
        const SizedBox(height: 14),
        if (visibleCustomers.isEmpty)
          _buildEmptyState()
        else if (widget.isDesktop)
          _buildDesktopTable(visibleCustomers)
        else
          Column(
            children: visibleCustomers
                .map(
                  (customer) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildMobileCard(customer),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  Widget _buildFilterToolbar({
    required List<AdminCustomerModel> visibleCustomers,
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
                    Expanded(flex: 4, child: _buildSearchField()),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: _buildAreaDropdown()),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: _buildAssignmentStatusDropdown()),
                  ],
                )
              else ...[
                _buildSearchField(),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: _buildAreaDropdown()),
                    const SizedBox(width: 10),
                    Expanded(child: _buildAssignmentStatusDropdown()),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  BaseText(
                    value:
                        'Showing ${visibleCustomers.length} customers • ${_selectedCustomerIds.length} selected',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (_store.hasAssignmentFilters)
                    TextButton.icon(
                      key: const Key('admin_assignment_clear_filters'),
                      onPressed: () {
                        widget.searchController.clear();
                        _store.resetAssignmentFilters();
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

  Widget _buildBulkAssignmentBar({
    required List<AdminRiderModel> activeRiders,
  }) {
    final hasSelection = _selectedCustomerIds.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: DropdownButtonFormField<String>(
              key: ValueKey('admin_assignment_target_rider_$_targetActiveRiderId'),
              initialValue: _targetActiveRiderId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Assign to Active Rider',
                prefixIcon: const Icon(
                  Icons.delivery_dining_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
                helperText: 'Inactive riders cannot be assigned new customers.',
                helperStyle: regularTextStyle(
                  fontSize: fontSize11,
                  color: AppColors.textSecondary,
                ),
                filled: true,
                fillColor: AppColors.background,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
              items: activeRiders
                  .map(
                    (rider) => DropdownMenuItem<String>(
                      value: rider.id,
                      child: BaseText(
                        value: '${rider.name} (${rider.assignedArea})',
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
              onChanged: activeRiders.isEmpty
                  ? null
                  : (value) => setState(() => _targetActiveRiderId = value),
            ),
          ),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                key: const Key('admin_assignment_remove_selected_button'),
                onPressed: hasSelection ? _confirmRemoveAssignments : null,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(
                    color: hasSelection ? AppColors.error : AppColors.border,
                  ),
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.link_off_rounded, size: 17),
                label: BaseText(
                  value: 'Remove Assignment',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: hasSelection ? AppColors.error : AppColors.disabled,
                  ),
                ),
              ),
              AppButton(
                key: const Key('admin_assignment_apply_button'),
                text: 'Assign Selected (${_selectedCustomerIds.length})',
                onPressed: hasSelection && _targetActiveRiderId != null
                    ? _confirmApplyAssignment
                    : null,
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

  Future<void> _confirmApplyAssignment() async {
    final rider = _store.findRiderById(_targetActiveRiderId);
    if (rider == null || !rider.isActive || _selectedCustomerIds.isEmpty) {
      return;
    }

    final count = _selectedCustomerIds.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('admin_assignment_confirm_dialog'),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: BaseText(
          value: 'Confirm Customer Assignment',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize18,
            color: AppColors.textPrimary,
          ),
        ),
        content: BaseText(
          value:
              'Assign $count selected customer${count == 1 ? '' : 's'} to active rider ${rider.name} (${rider.assignedArea})?',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize13,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
        actions: [
          TextButton(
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
            key: const Key('admin_assignment_confirm_apply_button'),
            text: 'Confirm Assign',
            width: 140,
            height: 40,
            borderRadius: 12,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;
    final success = _store.assignCustomersToRider(
      customerIds: _selectedCustomerIds.toList(),
      riderId: rider.id,
    );
    if (!success) return;

    setState(() => _selectedCustomerIds.clear());
    widget.onShowFeedback(
      'Assigned $count customer${count == 1 ? '' : 's'} to ${rider.name}.',
    );
  }

  Future<void> _confirmRemoveAssignments() async {
    if (_selectedCustomerIds.isEmpty) return;

    final count = _selectedCustomerIds.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const Key('admin_assignment_remove_confirm_dialog'),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: BaseText(
          value: 'Remove Rider Assignment',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize18,
            color: AppColors.textPrimary,
          ),
        ),
        content: BaseText(
          value:
              'Remove assigned riders from $count selected customer${count == 1 ? '' : 's'}?',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize13,
            color: AppColors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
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
            key: const Key('admin_assignment_confirm_remove_button'),
            text: 'Remove',
            width: 112,
            height: 40,
            borderRadius: 12,
            backgroundColor: AppColors.error,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;
    _store.removeCustomerAssignments(_selectedCustomerIds.toList());
    setState(() => _selectedCustomerIds.clear());
    widget.onShowFeedback('Removed rider assignment for $count customer(s).');
  }

  Widget _buildSearchField() {
    return TextField(
      key: const Key('admin_assignment_search_field'),
      controller: widget.searchController,
      onChanged: _store.setAssignmentSearchQuery,
      style: regularTextStyle(
        fontSize: fontSize13,
        color: AppColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: 'Search customer by name or ID...',
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 20,
          color: AppColors.textSecondary,
        ),
        suffixIcon: _store.assignmentSearchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  widget.searchController.clear();
                  _store.setAssignmentSearchQuery('');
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
      ),
    );
  }

  Widget _buildAreaDropdown() {
    return DropdownButtonFormField<String?>(
      key: ValueKey('admin_assignment_area_${_store.assignmentAreaFilter}'),
      initialValue: _store.assignmentAreaFilter,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Delivery Area',
        prefixIcon: const Icon(
          Icons.location_on_outlined,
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
      items: [
        DropdownMenuItem<String?>(
          value: null,
          child: BaseText(
            value: 'All Delivery Areas',
            showTranslation: false,
            style: regularTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        ...kAdminDeliveryAreas.map(
          (area) => DropdownMenuItem<String?>(
            value: area,
            child: BaseText(
              value: area,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
      onChanged: _store.setAssignmentAreaFilter,
    );
  }

  Widget _buildAssignmentStatusDropdown() {
    return DropdownButtonFormField<AdminCustomerAssignmentFilter>(
      key: ValueKey(
        'admin_assignment_status_${_store.assignmentStatusFilter.name}',
      ),
      initialValue: _store.assignmentStatusFilter,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Assignment Status',
        prefixIcon: const Icon(
          Icons.assignment_ind_outlined,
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
      items: AdminCustomerAssignmentFilter.values
          .map(
            (filter) => DropdownMenuItem<AdminCustomerAssignmentFilter>(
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
        if (value != null) _store.setAssignmentStatusFilter(value);
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Center(
        child: BaseText(
          value: 'No customers match your assignment filters.',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize13,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopTable(List<AdminCustomerModel> customers) {
    final allVisibleSelected =
        customers.isNotEmpty &&
        customers.every((c) => _selectedCustomerIds.contains(c.id));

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
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 44,
                            child: Checkbox(
                              key: const Key('admin_assignment_select_all'),
                              value: allVisibleSelected,
                              activeColor: AppColors.primary,
                              onChanged: (checked) {
                                setState(() {
                                  if (checked == true) {
                                    _selectedCustomerIds.addAll(
                                      customers.map((c) => c.id),
                                    );
                                  } else {
                                    _selectedCustomerIds.removeAll(
                                      customers.map((c) => c.id),
                                    );
                                  }
                                });
                              },
                            ),
                          ),
                          SizedBox(width: 122, child: _header('Customer ID')),
                          Expanded(flex: 2, child: _header('Customer Name')),
                          Expanded(flex: 3, child: _header('Delivery Address')),
                          SizedBox(width: 128, child: _header('Delivery Area')),
                          Expanded(flex: 2, child: _header('Assigned Rider')),
                          SizedBox(width: 118, child: _header('Status')),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    ...customers.asMap().entries.map((entry) {
                      final index = entry.key;
                      final customer = entry.value;
                      final assignedRider = _store.assignedRiderForCustomer(
                        customer.id,
                      );
                      final selected = _selectedCustomerIds.contains(
                        customer.id,
                      );

                      return InkWell(
                        key: Key('admin_assignment_row_${customer.id}'),
                        onTap: () {
                          setState(() {
                            if (selected) {
                              _selectedCustomerIds.remove(customer.id);
                            } else {
                              _selectedCustomerIds.add(customer.id);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary.withValues(alpha: 0.05)
                                : null,
                            border: index == customers.length - 1
                                ? null
                                : const Border(
                                    bottom: BorderSide(color: AppColors.border),
                                  ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 44,
                                child: Checkbox(
                                  key: Key(
                                    'admin_assignment_check_${customer.id}',
                                  ),
                                  value: selected,
                                  activeColor: AppColors.primary,
                                  onChanged: (checked) {
                                    setState(() {
                                      if (checked == true) {
                                        _selectedCustomerIds.add(customer.id);
                                      } else {
                                        _selectedCustomerIds.remove(
                                          customer.id,
                                        );
                                      }
                                    });
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 122,
                                child: BaseText(
                                  value: customer.id,
                                  showTranslation: false,
                                  style: semiBoldTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: BaseText(
                                  value: customer.name,
                                  showTranslation: false,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: boldTextStyle(
                                    fontSize: fontSize13,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: BaseText(
                                    value: customer.address,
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
                                width: 128,
                                child: BaseText(
                                  value: customer.area,
                                  showTranslation: false,
                                  style: mediumTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: BaseText(
                                  value: assignedRider == null
                                      ? 'Unassigned'
                                      : assignedRider.isActive
                                      ? assignedRider.name
                                      : '${assignedRider.name} (Inactive)',
                                  showTranslation: false,
                                  style: semiBoldTextStyle(
                                    fontSize: fontSize12,
                                    color: assignedRider == null
                                        ? AppColors.textSecondary
                                        : AppColors.primary,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 118,
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: RiderRouteStatusPill(
                                    label: assignedRider != null
                                        ? 'Assigned'
                                        : 'Unassigned',
                                    isPositive: assignedRider != null,
                                  ),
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

  Widget _buildMobileCard(AdminCustomerModel customer) {
    final assignedRider = _store.assignedRiderForCustomer(customer.id);
    final selected = _selectedCustomerIds.contains(customer.id);

    return InkWell(
      onTap: () {
        setState(() {
          if (selected) {
            _selectedCustomerIds.remove(customer.id);
          } else {
            _selectedCustomerIds.add(customer.id);
          }
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: selected,
              activeColor: AppColors.primary,
              onChanged: (checked) {
                setState(() {
                  if (checked == true) {
                    _selectedCustomerIds.add(customer.id);
                  } else {
                    _selectedCustomerIds.remove(customer.id);
                  }
                });
              },
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: BaseText(
                          value: '${customer.name} (${customer.id})',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      RiderRouteStatusPill(
                        label: assignedRider != null
                            ? 'Assigned'
                            : 'Unassigned',
                        isPositive: assignedRider != null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  BaseText(
                    value: '${customer.area} — ${customer.address}',
                    showTranslation: false,
                    style: regularTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  BaseText(
                    value: assignedRider != null
                        ? 'Rider: ${assignedRider.name}'
                        : 'Rider: None assigned',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
