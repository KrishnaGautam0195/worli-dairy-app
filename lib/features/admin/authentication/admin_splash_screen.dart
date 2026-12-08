import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/font_sizes.dart';
import '../../../core/utils/text_styles.dart';
import '../../../core/widgets/base_text.dart';
import '../presentation/widgets/worli_dairy_logo.dart';

/// Dedicated Worli Dairy Admin Web splash screen shown once per fresh web session.
class AdminSplashScreen extends StatelessWidget {
  const AdminSplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 520;
            final logoSize = isCompact ? 96.0 : 120.0;
            final cardWidth = isCompact ? constraints.maxWidth - 32 : 420.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 16 : 24,
                vertical: 28,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 56).clamp(
                    0,
                    double.infinity,
                  ),
                ),
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 550),
                    curve: Curves.easeOutCubic,
                    tween: Tween(begin: 0.92, end: 1.0),
                    builder: (context, scale, child) {
                      final opacity = ((scale - 0.92) / 0.08).clamp(0.0, 1.0);
                      return Opacity(
                        opacity: opacity,
                        child: Transform.scale(scale: scale, child: child),
                      );
                    },
                    child: Container(
                      width: cardWidth,
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 24 : 36,
                        vertical: isCompact ? 32 : 40,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            blurRadius: 28,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          WorliDairyLogo(
                            size: logoSize,
                            borderRadius: 24,
                            padding: 12,
                            backgroundColor: AppColors.background,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.08),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          const SizedBox(height: 22),
                          BaseText(
                            value: 'Worli Dairy',
                            showTranslation: false,
                            textAlign: TextAlign.center,
                            style: extraBoldTextStyle(
                              fontSize: isCompact ? fontSize22 : fontSize26,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.35),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.7),
                              ),
                            ),
                            child: BaseText(
                              value: 'ADMIN PORTAL',
                              showTranslation: false,
                              style: boldTextStyle(
                                fontSize: fontSize11,
                                color: AppColors.textPrimary,
                              ).copyWith(letterSpacing: 1.2),
                            ),
                          ),
                          const SizedBox(height: 16),
                          BaseText(
                            value: 'Operations, Demand & Dispatch Management',
                            showTranslation: false,
                            textAlign: TextAlign.center,
                            style: regularTextStyle(
                              fontSize: fontSize13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: 180,
                            child: TweenAnimationBuilder<double>(
                              duration: const Duration(milliseconds: 1400),
                              curve: Curves.easeInOut,
                              tween: Tween(begin: 0.12, end: 1.0),
                              builder: (context, progress, _) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: progress,
                                    minHeight: 5,
                                    backgroundColor: AppColors.background,
                                    color: AppColors.primary,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 10),
                          BaseText(
                            value: 'Loading admin workspace...',
                            showTranslation: false,
                            style: mediumTextStyle(
                              fontSize: fontSize11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
