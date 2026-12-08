import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'widgets/product_form.dart';

/// Admin screen for adding a new dairy product to local UI state.
class AdminAddProductScreen extends StatelessWidget {
  const AdminAddProductScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      activeSection: AdminNavSection.products,
      onSelectSection: (section) {
        if (section == AdminNavSection.products) {
          Navigator.of(context).pop();
          return;
        }
        Get.toNamed(section.route);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 640;

          return SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 920),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            BaseText(
                              value: 'Add Product',
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: isMobile ? fontSize20 : fontSize24,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            BaseText(
                              value:
                                  'Create a new dairy product with category, unit, INR price, and availability.',
                              showTranslation: false,
                              style: regularTextStyle(
                                fontSize: fontSize13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          label: BaseText(
                            value: 'Back to Product List',
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize13,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ProductForm(
                      submitLabel: 'Save Product',
                      onCancel: () => Navigator.of(context).pop(),
                      onSave: (created) => Navigator.of(context).pop(created),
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
}
