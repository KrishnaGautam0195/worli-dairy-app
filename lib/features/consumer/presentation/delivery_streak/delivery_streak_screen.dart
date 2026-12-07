import 'package:flutter/material.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/offer_reward_presentation_item.dart';
import '../widgets/consumer_dashboard_widgets.dart';
import 'delivery_streak_controller.dart';

class ConsumerDeliveryStreakScreen
    extends BaseView<ConsumerDeliveryStreakController> {
  ConsumerDeliveryStreakScreen({super.key});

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
        value: 'Delivery Streak & Rewards',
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
                _buildStreakSummaryCard(),
                const SizedBox(height: 14),
                _buildVacationPauseInfoCard(),
                const SizedBox(height: 20),
                _buildMilestonesSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStreakSummaryCard() {
    return ConsumerDashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.32),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  size: 28,
                  color: AppColors.reward,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseText(
                      value: 'Current Streak',
                      showTranslation: false,
                      style: mediumTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    BaseText(
                      value: '— Days',
                      showTranslation: false,
                      style: extraBoldTextStyle(
                        fontSize: fontSize24,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: BaseText(
                  value: 'Placeholder',
                  showTranslation: false,
                  style: mediumTextStyle(
                    fontSize: fontSize11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          BaseText(
            value: 'Consecutive successful delivery days: —',
            showTranslation: false,
            style: semiBoldTextStyle(
              fontSize: fontSize13,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(7, (index) {
              return Expanded(
                child: Container(
                  height: 44,
                  margin: EdgeInsets.only(right: index < 6 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      BaseText(
                        value: 'D${index + 1}',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: AppColors.disabled,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'How Delivery Streaks Work',
                  showTranslation: false,
                  style: semiBoldTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value:
                      'Streaks depend on consecutive successful delivery days and no failed payment. The server calculates your actual streak.',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize12,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVacationPauseInfoCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.pause_circle_outline_rounded,
            size: 19,
            color: AppColors.info,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BaseText(
              value:
                  'Vacation Pause & Streak Rule: The effect of subscription vacation pauses on delivery streaks is a business rule to be finalized in backend logic and documentation.',
              showTranslation: false,
              style: mediumTextStyle(
                fontSize: fontSize12,
                color: AppColors.info,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMilestonesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BaseText(
          value: 'Milestone Rewards',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize17,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        BaseText(
          value:
              'Rewards are calculated and granted by the server, preventing duplicate rewards.',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize12,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: MilestoneVisualState.values
              .map((state) => _MilestoneStatePill(state: state))
              .toList(),
        ),
        const SizedBox(height: 12),
        ...controller.milestones.map(
          (milestone) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildMilestoneCard(milestone),
          ),
        ),
      ],
    );
  }

  Widget _buildMilestoneCard(MilestoneRewardPresentationItem item) {
    final state = item.defaultPreviewState;
    return ConsumerDashboardCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                child: Icon(
                  item.rewardIcon,
                  size: 22,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BaseText(
                      value: '${item.days} Days Milestone',
                      showTranslation: false,
                      style: boldTextStyle(
                        fontSize: fontSize15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    BaseText(
                      value: item.rewardExample,
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: _MilestoneStatePill(state: state),
          ),
        ],
      ),
    );
  }
}

class _MilestoneStatePill extends StatelessWidget {
  final MilestoneVisualState state;

  const _MilestoneStatePill({required this.state});

  @override
  Widget build(BuildContext context) {
    final color = state.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(state.icon, size: 14, color: color),
          const SizedBox(width: 5),
          BaseText(
            value: state.label,
            showTranslation: false,
            style: semiBoldTextStyle(
              fontSize: fontSize11,
              color: state == MilestoneVisualState.locked
                  ? AppColors.textSecondary
                  : color,
            ),
          ),
        ],
      ),
    );
  }
}
