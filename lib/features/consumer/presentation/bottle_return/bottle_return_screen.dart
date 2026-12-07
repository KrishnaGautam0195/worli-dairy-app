import 'package:flutter/material.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import 'bottle_return_controller.dart';

class ConsumerBottleReturnScreen
    extends BaseView<ConsumerBottleReturnController> {
  ConsumerBottleReturnScreen({super.key});

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      elevation: 0,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
      title: BaseText(
        value: 'Empty Glass Bottle Return',
        showTranslation: false,
        style: boldTextStyle(
          fontSize: fontSize18,
          color: AppColors.textPrimary,
        ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: AppColors.border),
      ),
    );
  }

  @override
  Widget body(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _BottleCountCard(
                        icon: Icons.hourglass_bottom_rounded,
                        label: 'Empty Bottles Due',
                        value: '—',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _BottleCountCard(
                        icon: Icons.check_circle_outline_rounded,
                        label: 'Bottles Returned',
                        value: '—',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ConsumerDashboardCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 44,
                            width: 44,
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.28),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.recycling_rounded,
                              size: 24,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: BaseText(
                              value: 'How Bottle Return Works',
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize16,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _stepText(
                        '1. Rinse empty glass milk bottles cleanly after use.',
                      ),
                      _stepText(
                        '2. Place them in your morning delivery bag or doorstep spot before 5:00 AM.',
                      ),
                      _stepText(
                        '3. Your delivery rider collects empty bottles during your next drop-off.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.info.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: AppColors.info,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BaseText(
                          value:
                              'Bottle return counts are tracked via rider pickup logs and synced from the backend.',
                          showTranslation: false,
                          style: mediumTextStyle(
                            fontSize: fontSize13,
                            color: AppColors.info,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: BaseText(
        value: text,
        showTranslation: false,
        style: regularTextStyle(
          fontSize: fontSize13,
          color: AppColors.textSecondary,
          height: 1.45,
        ),
      ),
    );
  }
}

class _BottleCountCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _BottleCountCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ConsumerDashboardCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(height: 10),
          BaseText(
            value: value,
            showTranslation: false,
            style: extraBoldTextStyle(
              fontSize: fontSize24,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          BaseText(
            value: label,
            showTranslation: false,
            style: mediumTextStyle(
              fontSize: fontSize12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
