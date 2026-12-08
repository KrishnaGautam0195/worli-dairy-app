import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_demand_model.dart';

/// Product-wise demand table on desktop and responsive cards on tablet/mobile.
class DemandProductTable extends StatelessWidget {
  const DemandProductTable({
    super.key,
    required this.items,
    required this.isDesktop,
    required this.isLocked,
    required this.onViewDetails,
    required this.onDemoAdjust,
  });

  final List<AdminDemandProductItem> items;
  final bool isDesktop;
  final bool isLocked;
  final ValueChanged<AdminDemandProductItem> onViewDetails;
  final ValueChanged<AdminDemandProductItem> onDemoAdjust;

  @override
  Widget build(BuildContext context) {
    if (!isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: items
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _DemandProductMobileCard(
                  item: item,
                  isLocked: isLocked,
                  onViewDetails: () => onViewDetails(item),
                  onDemoAdjust: () => onDemoAdjust(item),
                ),
              ),
            )
            .toList(),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tableWidth = constraints.maxWidth < 1020
              ? 1020.0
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
                          Expanded(flex: 3, child: _header('Product Name')),
                          Expanded(flex: 2, child: _header('Category')),
                          SizedBox(width: 64, child: _header('Unit')),
                          SizedBox(
                            width: 102,
                            child: _header('Subscription', alignEnd: true),
                          ),
                          SizedBox(
                            width: 86,
                            child: _header('Add-ons', alignEnd: true),
                          ),
                          SizedBox(
                            width: 96,
                            child: _header('Adj / Skips', alignEnd: true),
                          ),
                          SizedBox(
                            width: 112,
                            child: _header('Final Demand', alignEnd: true),
                          ),
                          Expanded(
                            flex: 3,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 16),
                              child: _header('Packing Notes'),
                            ),
                          ),
                          SizedBox(
                            width: 120,
                            child: _header('Actions', alignEnd: true),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    ...items.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return _buildDesktopRow(
                        item: item,
                        isLast: index == items.length - 1,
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

  Widget _buildDesktopRow({
    required AdminDemandProductItem item,
    required bool isLast,
  }) {
    return InkWell(
      key: Key('admin_demand_row_${item.id}'),
      onTap: () => onViewDetails(item),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : const Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: BaseText(
                value: item.productName,
                showTranslation: false,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: boldTextStyle(
                  fontSize: fontSize14,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: BaseText(
                value: item.category,
                showTranslation: false,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: mediumTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            SizedBox(
              width: 64,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: BaseText(
                    value: item.unit,
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize11,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 102,
              child: BaseText(
                value: formatDemandNumber(item.subscriptionQuantity),
                showTranslation: false,
                textAlign: TextAlign.right,
                style: semiBoldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            SizedBox(
              width: 86,
              child: BaseText(
                value: '+${formatDemandNumber(item.addOnQuantity)}',
                showTranslation: false,
                textAlign: TextAlign.right,
                style: semiBoldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.info,
                ),
              ),
            ),
            SizedBox(
              width: 96,
              child: BaseText(
                value: formatDemandNumber(item.adjustmentsQuantity),
                showTranslation: false,
                textAlign: TextAlign.right,
                style: semiBoldTextStyle(
                  fontSize: fontSize13,
                  color: item.adjustmentsQuantity < 0
                      ? AppColors.error
                      : AppColors.textSecondary,
                ),
              ),
            ),
            SizedBox(
              width: 112,
              child: BaseText(
                value: formatDemandWithUnit(item.finalQuantity, item.unit),
                showTranslation: false,
                textAlign: TextAlign.right,
                style: boldTextStyle(
                  fontSize: fontSize14,
                  color: AppColors.primary,
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(left: 16, right: 8),
                child: BaseText(
                  value: item.packingNote,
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
              width: 120,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    key: Key('admin_demand_details_${item.id}'),
                    tooltip: 'View demand details',
                    onPressed: () => onViewDetails(item),
                    icon: const Icon(
                      Icons.visibility_outlined,
                      size: 19,
                      color: AppColors.primary,
                    ),
                  ),
                  IconButton(
                    key: Key('admin_demand_adjust_${item.id}'),
                    tooltip: isLocked
                        ? 'Disabled while demand sheet is Locked'
                        : 'Demo adjust skip/add-on',
                    onPressed: isLocked ? null : () => onDemoAdjust(item),
                    icon: Icon(
                      Icons.tune_rounded,
                      size: 19,
                      color: isLocked ? AppColors.disabled : AppColors.reward,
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
}

class _DemandProductMobileCard extends StatelessWidget {
  const _DemandProductMobileCard({
    required this.item,
    required this.isLocked,
    required this.onViewDetails,
    required this.onDemoAdjust,
  });

  final AdminDemandProductItem item;
  final bool isLocked;
  final VoidCallback onViewDetails;
  final VoidCallback onDemoAdjust;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: Key('admin_demand_card_${item.id}'),
      onTap: onViewDetails,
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
                        value: item.productName,
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      BaseText(
                        value: '${item.category} • Unit: ${item.unit}',
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: BaseText(
                    value: formatDemandWithUnit(item.finalQuantity, item.unit),
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize14,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _statCell(
                      'Subscription',
                      formatDemandWithUnit(
                        item.subscriptionQuantity,
                        item.unit,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _statCell(
                      'Add-ons',
                      '+${formatDemandWithUnit(item.addOnQuantity, item.unit)}',
                      color: AppColors.info,
                    ),
                  ),
                  Expanded(
                    child: _statCell(
                      'Adj / Skips',
                      '${formatDemandNumber(item.adjustmentsQuantity)} ${item.unit}',
                      color: item.adjustmentsQuantity < 0
                          ? AppColors.error
                          : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            BaseText(
              value: item.packingNote,
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onViewDetails,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                  ),
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: BaseText(
                    value: 'View Details',
                    showTranslation: false,
                    style: semiBoldTextStyle(
                      fontSize: fontSize12,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: isLocked ? null : onDemoAdjust,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: BorderSide(
                      color: isLocked ? AppColors.border : AppColors.reward,
                    ),
                  ),
                  icon: const Icon(Icons.tune_rounded, size: 16),
                  label: BaseText(
                    value: isLocked ? 'Locked' : 'Adjust (Demo)',
                    showTranslation: false,
                    style: mediumTextStyle(
                      fontSize: fontSize12,
                      color: isLocked
                          ? AppColors.disabled
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCell(
    String label,
    String value, {
    Color color = AppColors.textPrimary,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BaseText(
          value: label,
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize11,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        BaseText(
          value: value,
          showTranslation: false,
          style: boldTextStyle(fontSize: fontSize12, color: color),
        ),
      ],
    );
  }
}
