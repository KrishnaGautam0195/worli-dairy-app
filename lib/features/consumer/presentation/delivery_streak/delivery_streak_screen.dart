import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/base_view/base_view.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/base_text.dart';
import '../../models/consumer_models.dart';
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
      child: Obx(() {
        if (controller.isLoading.value &&
            !controller.overview.value.hasStreakData &&
            controller.overview.value.milestones.isEmpty &&
            controller.errorMessage.value == null) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        if (controller.errorMessage.value != null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ConsumerDashboardCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 36,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 10),
                    BaseText(
                      value: controller.errorMessage.value!,
                      showTranslation: false,
                      textAlign: TextAlign.center,
                      style: regularTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppButton(
                      text: 'Retry',
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      borderRadius: 12,
                      backgroundColor: AppColors.primary,
                      textColor: AppColors.surface,
                      onPressed: controller.loadStreak,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final streak = controller.overview.value;
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: controller.loadStreak,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildStreakSummaryCard(streak),
                    const SizedBox(height: 14),
                    _buildVacationPauseCard(streak),
                    const SizedBox(height: 20),
                    _buildMilestonesSection(streak),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildStreakSummaryCard(DeliveryStreakOverview streak) {
    final streakDisplay = streak.hasStreakData
        ? '${streak.currentStreakDays} Days'
        : 'No streak recorded';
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
                      value: 'Current Delivery Streak',
                      showTranslation: false,
                      style: mediumTextStyle(
                        fontSize: fontSize12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    BaseText(
                      value: streakDisplay,
                      showTranslation: false,
                      style: extraBoldTextStyle(
                        fontSize: fontSize22,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (streak.longestStreakDays != null ||
              streak.lastDeliveredDate != null) ...[
            const SizedBox(height: 12),
            if (streak.longestStreakDays != null)
              BaseText(
                value: 'Longest Streak: ${streak.longestStreakDays} Days',
                showTranslation: false,
                style: semiBoldTextStyle(
                  fontSize: fontSize13,
                  color: AppColors.textPrimary,
                ),
              ),
            if (streak.lastDeliveredDate != null)
              BaseText(
                value:
                    'Last Delivered Date: ${IstTimeUtils.formatDisplayDate(streak.lastDeliveredDate)}',
                showTranslation: false,
                style: regularTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildVacationPauseCard(DeliveryStreakOverview streak) {
    final note =
        streak.pauseBehaviorNote ??
        'Scheduled vacation pauses do not reset your streak under backend streak rules; missed/unfulfilled delivery days follow server evaluation.';
    return ConsumerDashboardCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.pause_circle_outline_rounded,
            size: 20,
            color: AppColors.info,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: 'Vacation Pause Behavior',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                BaseText(
                  value: note,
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

  Widget _buildMilestonesSection(DeliveryStreakOverview streak) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BaseText(
          value: 'Milestone Rewards',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize16,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        if (streak.milestones.isEmpty)
          ConsumerDashboardCard(
            child: BaseText(
              value: 'No milestone rewards returned by the backend yet.',
              showTranslation: false,
              style: regularTextStyle(
                fontSize: fontSize13,
                color: AppColors.textSecondary,
              ),
            ),
          )
        else
          ...streak.milestones.map(
            (m) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ConsumerDashboardCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.accent.withValues(alpha: 0.3),
                      child: Text(
                        '${m.milestoneDays}d',
                        style: boldTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BaseText(
                            value: '${m.milestoneDays}-Day Milestone',
                            showTranslation: false,
                            style: boldTextStyle(
                              fontSize: fontSize14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          BaseText(
                            value: m.displayReward,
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
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: BaseText(
                        value: m.rewardStatus.toUpperCase(),
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
