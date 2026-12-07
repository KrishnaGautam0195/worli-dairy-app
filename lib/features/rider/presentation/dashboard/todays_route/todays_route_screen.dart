import 'package:flutter/material.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import 'todays_route_controller.dart';

class RiderTodaysRouteScreen extends BaseView<RiderTodaysRouteController> {
  RiderTodaysRouteScreen({super.key});

  static const List<Map<String, String>> _placeholderStops = [
    {
      'customer': 'Customer Stop #1 (Placeholder)',
      'address': 'Sea View Apartments, Worli Sea Face, Mumbai',
      'items': 'A2 Cow Milk • 1 L (2 bottles)',
    },
    {
      'customer': 'Customer Stop #2 (Placeholder)',
      'address': 'Ocean Crest CHS, Dr. Annie Besant Rd, Worli',
      'items': 'Buffalo Milk • 500 ml (1 pouch), Fresh Paneer • 200 g',
    },
    {
      'customer': 'Customer Stop #3 (Placeholder)',
      'address': 'Lotus Residency, Worli Naka, Mumbai',
      'items': 'Full Cream Milk • 1 L (1 bottle), Curd • 400 g',
    },
  ];

  @override
  Color pageBackgroundColor() => AppColors.background;

  @override
  PreferredSizeWidget? appBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      surfaceTintColor: AppColors.surface,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: BaseText(
        value: "Today's Route",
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
    final user = controller.currentUser;

    if (!controller.hasAssignedRoute) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.route_outlined,
                    size: 30,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 16),
                BaseText(
                  value: 'No Route Assigned Today',
                  showTranslation: false,
                  textAlign: TextAlign.center,
                  style: boldTextStyle(
                    fontSize: fontSize18,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                BaseText(
                  value:
                      'Hi ${user?.name ?? 'Rider'}, you are signed in and active. Admin has not assigned a delivery route to your account for today.',
                  showTranslation: false,
                  textAlign: TextAlign.center,
                  style: regularTextStyle(
                    fontSize: fontSize14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: user?.assignedRouteName ?? 'Assigned Morning Route',
                  showTranslation: false,
                  style: boldTextStyle(
                    fontSize: fontSize18,
                    color: AppColors.surface,
                  ),
                ),
                const SizedBox(height: 6),
                BaseText(
                  value:
                      'Rider: ${user?.name ?? ''} • ${_placeholderStops.length} placeholder stops',
                  showTranslation: false,
                  style: regularTextStyle(
                    fontSize: fontSize13,
                    color: AppColors.surface.withValues(alpha: 0.88),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ..._placeholderStops.map(
            (stop) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: BaseText(
                            value: stop['customer']!,
                            showTranslation: false,
                            style: semiBoldTextStyle(
                              fontSize: fontSize15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    BaseText(
                      value: stop['address']!,
                      showTranslation: false,
                      style: regularTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: BaseText(
                        value: stop['items']!,
                        showTranslation: false,
                        style: mediumTextStyle(
                          fontSize: fontSize12,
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
      ),
    );
  }
}
