import 'package:flutter/material.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../models/admin_report_model.dart';

/// Date preset chips (`Today`, `Yesterday`, `Last 7 Days`, `Last 30 Days`, `Custom`).
class ReportDateFilterBar extends StatelessWidget {
  const ReportDateFilterBar({
    super.key,
    required this.activePreset,
    required this.periodLabel,
    required this.onSelectPreset,
    required this.onPickCustomRange,
  });

  final AdminReportDatePreset activePreset;
  final String periodLabel;
  final ValueChanged<AdminReportDatePreset> onSelectPreset;
  final VoidCallback onPickCustomRange;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: AdminReportDatePreset.values.map((preset) {
              final selected = preset == activePreset;
              return ChoiceChip(
                key: Key('admin_report_date_${preset.name}'),
                avatar: preset == AdminReportDatePreset.customRange
                    ? Icon(
                        Icons.date_range_rounded,
                        size: 16,
                        color: selected ? AppColors.surface : AppColors.primary,
                      )
                    : null,
                label: BaseText(
                  value: preset.label,
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize12,
                    color: selected ? AppColors.surface : AppColors.textPrimary,
                  ),
                ),
                selected: selected,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.background,
                side: BorderSide(
                  color: selected ? AppColors.primary : AppColors.border,
                ),
                onSelected: (_) {
                  if (preset == AdminReportDatePreset.customRange) {
                    onPickCustomRange();
                  } else {
                    onSelectPreset(preset);
                  }
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              BaseText(
                value: 'Reporting Period: $periodLabel',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.primary,
                ),
              ),
              BaseText(
                value:
                    'Sample illustrative data only — not real financial or operational records',
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
