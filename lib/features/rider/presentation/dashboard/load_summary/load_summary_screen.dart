import 'package:flutter/material.dart';

import '../../../../../core/base_view/base_view.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../widgets/rider_placeholder_card.dart';
import 'load_summary_controller.dart';

class RiderLoadSummaryScreen extends BaseView<RiderLoadSummaryController> {
  RiderLoadSummaryScreen({super.key});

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
        value: 'Load Summary',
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
            icon: Icons.inventory_2_outlined,
            title: 'Load Summary',
            badgeText: 'Placeholder',
            description:
                'Total crates, milk bottles, and dairy items to load for today’s route will be listed here.',
          ),
        ],
      ),
    );
  }
}
