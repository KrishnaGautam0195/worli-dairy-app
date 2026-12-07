import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/font_sizes.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/base_text.dart';
import 'consumer_placeholder_card.dart';

/// Minimal placeholder screen used for secondary Consumer actions that will be
/// implemented in future modules (e.g. Delivery Details, Recharge, Instructions).
class ConsumerPlaceholderDestinationScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final String heading;
  final String description;

  const ConsumerPlaceholderDestinationScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.heading,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.surface,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: BaseText(
          value: title,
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
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConsumerPlaceholderCard(
            icon: icon,
            title: heading,
            badgeText: 'Coming soon',
            description: description,
          ),
        ),
      ),
    );
  }
}
