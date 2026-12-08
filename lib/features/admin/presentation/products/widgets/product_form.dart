import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_product_model.dart';
import 'product_image_preview.dart';
import 'product_status_badge.dart';

/// Shared validated form used by both Add Product and Edit Product screens.
class ProductForm extends StatefulWidget {
  const ProductForm({
    super.key,
    this.initialProduct,
    required this.submitLabel,
    required this.onCancel,
    required this.onSave,
  });

  final AdminProductModel? initialProduct;
  final String submitLabel;
  final VoidCallback onCancel;
  final ValueChanged<AdminProductModel> onSave;

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _priceController;

  String? _selectedCategory;
  String? _selectedUnit;
  late AdminProductImagePreset _selectedImagePreset;
  late bool _isActive;
  bool _showValidationBanner = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.initialProduct;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    _priceController = TextEditingController(
      text: existing != null
          ? (existing.priceInr == existing.priceInr.roundToDouble()
                ? existing.priceInr.toInt().toString()
                : existing.priceInr.toStringAsFixed(2))
          : '',
    );
    _selectedCategory = existing?.category;
    _selectedUnit = existing?.unit;
    _selectedImagePreset =
        existing?.imagePreset ?? AdminProductImagePreset.milkBottle;
    _isActive = existing?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  List<String> get _categoryOptions {
    if (_selectedCategory == null ||
        kAdminProductCategories.contains(_selectedCategory)) {
      return kAdminProductCategories;
    }
    return [...kAdminProductCategories, _selectedCategory!];
  }

  List<String> get _unitOptions {
    if (_selectedUnit == null || kAdminProductUnits.contains(_selectedUnit)) {
      return kAdminProductUnits;
    }
    return [...kAdminProductUnits, _selectedUnit!];
  }

  void _handleSubmit() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      setState(() => _showValidationBanner = true);
      return;
    }

    setState(() => _showValidationBanner = false);

    final parsedPrice = double.parse(_priceController.text.trim());
    final existing = widget.initialProduct;
    final result = AdminProductModel(
      id: existing?.id ?? 'prod_${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory!,
      unit: _selectedUnit!,
      priceInr: parsedPrice,
      imagePreset: _selectedImagePreset,
      isActive: _isActive,
      lastUpdated: 'Just now',
    );
    widget.onSave(result);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isTwoColumn = constraints.maxWidth >= 720;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_showValidationBanner) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline_rounded,
                          size: 18,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: BaseText(
                            value:
                                'Please complete all required fields with a valid positive price before saving.',
                            showTranslation: false,
                            style: mediumTextStyle(
                              fontSize: fontSize12,
                              color: AppColors.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                _buildImagePreviewSection(),
                const SizedBox(height: 20),
                if (isTwoColumn)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildNameField()),
                      const SizedBox(width: 16),
                      Expanded(child: _buildPriceField()),
                    ],
                  )
                else ...[
                  _buildNameField(),
                  const SizedBox(height: 16),
                  _buildPriceField(),
                ],
                const SizedBox(height: 16),
                if (isTwoColumn)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildCategoryField()),
                      const SizedBox(width: 16),
                      Expanded(child: _buildUnitField()),
                    ],
                  )
                else ...[
                  _buildCategoryField(),
                  const SizedBox(height: 16),
                  _buildUnitField(),
                ],
                const SizedBox(height: 16),
                _buildDescriptionField(),
                const SizedBox(height: 18),
                _buildAvailabilityTile(),
                const SizedBox(height: 24),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  alignment: WrapAlignment.end,
                  children: [
                    OutlinedButton(
                      key: const Key('admin_product_form_cancel_button'),
                      onPressed: widget.onCancel,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        minimumSize: const Size(120, 46),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: BaseText(
                        value: 'Cancel',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    AppButton(
                      key: const Key('admin_product_form_save_button'),
                      text: widget.submitLabel,
                      onPressed: _handleSubmit,
                      height: 46,
                      borderRadius: 12,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildImagePreviewSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BaseText(
            value: 'Product Image Preview (Static UI Placeholder)',
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ProductImagePreview(
                preset: _selectedImagePreset,
                size: 72,
                borderRadius: 16,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AdminProductImagePreset.values.map((preset) {
                    final selected = preset == _selectedImagePreset;
                    return ChoiceChip(
                      key: Key('admin_product_preset_${preset.name}'),
                      label: BaseText(
                        value: preset.label,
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
                      backgroundColor: AppColors.surface,
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                      onSelected: (_) {
                        setState(() => _selectedImagePreset = preset);
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      key: const Key('admin_product_name_field'),
      controller: _nameController,
      textInputAction: TextInputAction.next,
      style: regularTextStyle(
        fontSize: fontSize14,
        color: AppColors.textPrimary,
      ),
      decoration: _fieldDecoration(
        label: 'Product Name *',
        hint: 'e.g., Cow Milk',
        icon: Icons.local_drink_outlined,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Product name is required';
        }
        return null;
      },
    );
  }

  Widget _buildPriceField() {
    return TextFormField(
      key: const Key('admin_product_price_field'),
      controller: _priceController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      style: regularTextStyle(
        fontSize: fontSize14,
        color: AppColors.textPrimary,
      ),
      decoration: _fieldDecoration(
        label: 'Price (INR) *',
        hint: 'e.g., 30',
        icon: Icons.currency_rupee_rounded,
      ),
      validator: (value) {
        final raw = value?.trim() ?? '';
        if (raw.isEmpty) {
          return 'Price is required';
        }
        final parsed = double.tryParse(raw);
        if (parsed == null || parsed <= 0) {
          return 'Enter a valid positive price';
        }
        return null;
      },
    );
  }

  Widget _buildCategoryField() {
    return DropdownButtonFormField<String>(
      key: const Key('admin_product_category_field'),
      initialValue: _selectedCategory,
      isExpanded: true,
      decoration: _fieldDecoration(
        label: 'Category *',
        hint: 'Select category',
        icon: Icons.category_outlined,
      ),
      items: _categoryOptions
          .map(
            (category) => DropdownMenuItem<String>(
              value: category,
              child: BaseText(
                value: category,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize14,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          )
          .toList(),
      onChanged: (value) => setState(() => _selectedCategory = value),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Category is required';
        }
        return null;
      },
    );
  }

  Widget _buildUnitField() {
    return DropdownButtonFormField<String>(
      key: const Key('admin_product_unit_field'),
      initialValue: _selectedUnit,
      isExpanded: true,
      decoration: _fieldDecoration(
        label: 'Unit *',
        hint: 'Select unit',
        icon: Icons.straighten_rounded,
      ),
      items: _unitOptions
          .map(
            (unit) => DropdownMenuItem<String>(
              value: unit,
              child: BaseText(
                value: unit,
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize14,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          )
          .toList(),
      onChanged: (value) => setState(() => _selectedUnit = value),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Unit is required';
        }
        return null;
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      key: const Key('admin_product_description_field'),
      controller: _descriptionController,
      maxLines: 3,
      style: regularTextStyle(
        fontSize: fontSize14,
        color: AppColors.textPrimary,
      ),
      decoration: _fieldDecoration(
        label: 'Product Description (Optional)',
        hint: 'Short description for internal admin catalogue reference...',
        icon: Icons.notes_rounded,
      ),
    );
  }

  Widget _buildAvailabilityTile() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    BaseText(
                      value: 'Availability Status',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    ProductStatusBadge(isActive: _isActive),
                  ],
                ),
                const SizedBox(height: 4),
                BaseText(
                  value: _isActive
                      ? 'Active product: available for the product catalogue.'
                      : 'Inactive product: not available for new orders.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch.adaptive(
            key: const Key('admin_product_form_status_switch'),
            value: _isActive,
            activeThumbColor: AppColors.surface,
            activeTrackColor: AppColors.primary,
            onChanged: (value) => setState(() => _isActive = value),
          ),
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration({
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
      hintStyle: regularTextStyle(
        fontSize: fontSize13,
        color: AppColors.textSecondary.withValues(alpha: 0.7),
      ),
      filled: true,
      fillColor: AppColors.background,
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    );
  }
}
