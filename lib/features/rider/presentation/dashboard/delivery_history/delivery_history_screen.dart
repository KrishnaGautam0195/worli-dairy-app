import 'package:flutter/material.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../widgets/rider_placeholder_card.dart';
import 'delivery_history_controller.dart';

class RiderDeliveryHistoryScreen
    extends BaseView<RiderDeliveryHistoryController> {
  RiderDeliveryHistoryScreen({super.key});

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
        value: 'Delivery History',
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
    return const SingleChildScrollView(
      padding: EdgeInsets.all(20),
      child: Column(
        children: [
          RiderPlaceholderCard(
            icon: Icons.history_rounded,
            title: 'Delivery History',
            badgeText: 'Placeholder',
            description:
                'Completed, skipped, and past route delivery logs will appear here.',
          ),
        ],
      ),
    );
  }
}
