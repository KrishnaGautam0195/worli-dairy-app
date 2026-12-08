import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../customers/models/admin_customer_model.dart';
import '../models/admin_rider_route_model.dart';

/// Result payload emitted by [RouteFormDialog].
class RouteFormResult {
  const RouteFormResult({
    required this.name,
    required this.deliveryArea,
    required this.assignedRiderId,
    required this.orderedCustomerIds,
    required this.status,
  });

  final String name;
  final String deliveryArea;
  final String? assignedRiderId;
  final List<String> orderedCustomerIds;
  final AdminRouteStatus status;
}

/// Modal form dialog for creating or editing an Admin delivery route.
class RouteFormDialog extends StatefulWidget {
  const RouteFormDialog({
    super.key,
    this.initialRoute,
    required this.activeRiders,
    required this.allCustomers,
  });

  final AdminRouteModel? initialRoute;
  final List<AdminRiderModel> activeRiders;
  final List<AdminCustomerModel> allCustomers;

  @override
  State<RouteFormDialog> createState() => _RouteFormDialogState();
}

class _RouteFormDialogState extends State<RouteFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final TextEditingController _customerSearchController =
      TextEditingController();

  String? _selectedArea;
  String? _selectedRiderId;
  late final List<String> _orderedCustomerIds;
  late AdminRouteStatus _status;
  String _customerQuery = '';

  bool get _isEditing => widget.initialRoute != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialRoute;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _selectedArea = existing?.deliveryArea;

    // Only keep preselected rider if they are currently Active.
    final candidateRiderId = existing?.assignedRiderId;
    _selectedRiderId =
        candidateRiderId != null &&
            widget.activeRiders.any((r) => r.id == candidateRiderId)
        ? candidateRiderId
        : null;

    _orderedCustomerIds = List<String>.from(
      existing?.orderedCustomerIds ?? <String>[],
    );
    _status = existing?.status ?? AdminRouteStatus.active;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _customerSearchController.dispose();
    super.dispose();
  }

  List<AdminCustomerModel> get _filteredCustomers {
    final q = _customerQuery.trim().toLowerCase();
    return widget.allCustomers.where((c) {
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.id.toLowerCase().contains(q) ||
          c.area.toLowerCase().contains(q);
    }).toList();
  }

  void _toggleCustomer(String customerId, bool selected) {
    setState(() {
      if (selected) {
        if (!_orderedCustomerIds.contains(customerId)) {
          _orderedCustomerIds.add(customerId);
        }
      } else {
        _orderedCustomerIds.remove(customerId);
      }
    });
  }

  void _handleSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop(
      RouteFormResult(
        name: _nameController.text.trim(),
        deliveryArea: _selectedArea!,
        assignedRiderId: _selectedRiderId,
        orderedCustomerIds: List<String>.from(_orderedCustomerIds),
        status: _status,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final areaOptions = _selectedArea != null &&
            !kAdminDeliveryAreas.contains(_selectedArea)
        ? [...kAdminDeliveryAreas, _selectedArea!]
        : kAdminDeliveryAreas;
    final filteredCustomers = _filteredCustomers;

    return Dialog(
      key: const Key('admin_route_form_dialog'),
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 700),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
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
                            value: _isEditing
                                ? 'Edit Delivery Route'
                                : 'Create Delivery Route',
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize20,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          BaseText(
                            value:
                                'Plan route area, active rider, and ordered customer stops (Local Demo).',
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
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          key: const Key('admin_route_name_field'),
                          controller: _nameController,
                          style: regularTextStyle(
                            fontSize: fontSize14,
                            color: AppColors.textPrimary,
                          ),
                          decoration: _decoration(
                            label: 'Route Name *',
                            hint: 'e.g., Worli Sea Face Route A',
                            icon: Icons.route_outlined,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Route name is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          key: const Key('admin_route_area_field'),
                          initialValue: _selectedArea,
                          isExpanded: true,
                          decoration: _decoration(
                            label: 'Delivery Area *',
                            hint: 'Select primary area',
                            icon: Icons.location_on_outlined,
                          ),
                          items: areaOptions
                              .map(
                                (area) => DropdownMenuItem<String>(
                                  value: area,
                                  child: BaseText(
                                    value: area,
                                    showTranslation: false,
                                    style: regularTextStyle(
                                      fontSize: fontSize14,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _selectedArea = value),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Delivery area is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String?>(
                          key: const Key('admin_route_rider_field'),
                          initialValue: _selectedRiderId,
                          isExpanded: true,
                          decoration: _decoration(
                            label: 'Assigned Active Rider',
                            hint: 'Select an active rider (optional)',
                            icon: Icons.delivery_dining_outlined,
                          ),
                          items: [
                            DropdownMenuItem<String?>(
                              value: null,
                              child: BaseText(
                                value: 'Unassigned',
                                showTranslation: false,
                                style: regularTextStyle(
                                  fontSize: fontSize14,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            ...widget.activeRiders.map(
                              (rider) => DropdownMenuItem<String?>(
                                value: rider.id,
                                child: BaseText(
                                  value:
                                      '${rider.name} (${rider.assignedArea})',
                                  showTranslation: false,
                                  style: regularTextStyle(
                                    fontSize: fontSize14,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          onChanged: (value) =>
                              setState(() => _selectedRiderId = value),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    BaseText(
                                      value: 'Route Status',
                                      showTranslation: false,
                                      style: boldTextStyle(
                                        fontSize: fontSize13,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    BaseText(
                                      value: _status == AdminRouteStatus.active
                                          ? 'Active route ready for daily planning'
                                          : 'Inactive route paused from active schedule',
                                      showTranslation: false,
                                      style: regularTextStyle(
                                        fontSize: fontSize11,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch.adaptive(
                                key: const Key('admin_route_status_switch'),
                                value: _status == AdminRouteStatus.active,
                                activeThumbColor: AppColors.surface,
                                activeTrackColor: AppColors.primary,
                                onChanged: (active) {
                                  setState(() {
                                    _status = active
                                        ? AdminRouteStatus.active
                                        : AdminRouteStatus.inactive;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        BaseText(
                          value:
                              'Assigned Customers / Stops (${_orderedCustomerIds.length} selected)',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _customerSearchController,
                          onChanged: (val) =>
                              setState(() => _customerQuery = val),
                          style: regularTextStyle(
                            fontSize: fontSize12,
                            color: AppColors.textPrimary,
                          ),
                          decoration: InputDecoration(
                            hintText:
                                'Filter customers by name, ID, or area...',
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              size: 18,
                            ),
                            isDense: true,
                            filled: true,
                            fillColor: AppColors.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                color: AppColors.border,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          constraints: const BoxConstraints(maxHeight: 220),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: filteredCustomers.length,
                            separatorBuilder: (_, _) => const Divider(
                              height: 1,
                              color: AppColors.border,
                            ),
                            itemBuilder: (_, index) {
                              final customer = filteredCustomers[index];
                              final selected = _orderedCustomerIds.contains(
                                customer.id,
                              );
                              return CheckboxListTile(
                                key: Key(
                                  'admin_route_customer_check_${customer.id}',
                                ),
                                dense: true,
                                value: selected,
                                activeColor: AppColors.primary,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                title: BaseText(
                                  value: '${customer.name} (${customer.id})',
                                  showTranslation: false,
                                  style: semiBoldTextStyle(
                                    fontSize: fontSize12,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                subtitle: BaseText(
                                  value:
                                      '${customer.area} — ${customer.address}',
                                  showTranslation: false,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: regularTextStyle(
                                    fontSize: fontSize11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                onChanged: (val) => _toggleCustomer(
                                  customer.id,
                                  val == true,
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        minimumSize: const Size(110, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: BaseText(
                        value: 'Cancel',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    AppButton(
                      key: const Key('admin_route_form_save_button'),
                      text: _isEditing ? 'Update Route' : 'Create Route',
                      onPressed: _handleSave,
                      height: 44,
                      borderRadius: 12,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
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

  InputDecoration _decoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, size: 19, color: AppColors.primary),
      labelStyle: regularTextStyle(
        fontSize: fontSize13,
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
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
