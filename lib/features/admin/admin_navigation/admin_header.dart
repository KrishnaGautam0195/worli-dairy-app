import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/font_sizes.dart';
import '../../../core/utils/text_styles.dart';
import '../../../core/widgets/base_text.dart';
import '../models/admin_dashboard_models.dart';
import '../presentation/widgets/worli_dairy_logo.dart';

/// Top header bar for Worli Dairy Admin Web showing title, breadcrumbs, profile, and logout.
class AdminHeader extends StatelessWidget {
  const AdminHeader({
    super.key,
    required this.activeSection,
    required this.isMobile,
    required this.isDesktop,
    required this.adminEmail,
    required this.onOpenMobileDrawer,
    required this.onBreadcrumbHomeTap,
    required this.onLogout,
  });

  final AdminNavSection activeSection;
  final bool isMobile;
  final bool isDesktop;
  final String adminEmail;
  final VoidCallback onOpenMobileDrawer;
  final VoidCallback onBreadcrumbHomeTap;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (isMobile) ...[
            IconButton(
              key: const Key('admin_mobile_menu_button'),
              tooltip: 'Open navigation menu',
              onPressed: onOpenMobileDrawer,
              icon: const Icon(
                Icons.menu_rounded,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 4),
          ],
          const WorliDairyLogo(
            key: Key('admin_header_logo'),
            size: 34,
            borderRadius: 9,
            padding: 4,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BaseText(
                  value: activeSection.label,
                  showTranslation: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: boldTextStyle(
                    fontSize: isMobile ? fontSize16 : fontSize19,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    InkWell(
                      onTap: onBreadcrumbHomeTap,
                      child: BaseText(
                        value: 'Admin',
                        showTranslation: false,
                        style: semiBoldTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    Flexible(
                      child: BaseText(
                        value: ' / ${activeSection.label}',
                        showTranslation: false,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: regularTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: AppColors.primary,
                  child: BaseText(
                    value: 'AD',
                    showTranslation: false,
                    style: boldTextStyle(
                      fontSize: fontSize10,
                      color: AppColors.surface,
                    ),
                  ),
                ),
                if (isDesktop) ...[
                  const SizedBox(width: 8),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: 'Admin Manager',
                        showTranslation: false,
                        style: boldTextStyle(
                          fontSize: fontSize12,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      BaseText(
                        value: adminEmail,
                        showTranslation: false,
                        style: regularTextStyle(
                          fontSize: fontSize10,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (isMobile)
            IconButton(
              key: const Key('admin_topbar_logout_button'),
              tooltip: 'Logout',
              onPressed: onLogout,
              icon: const Icon(
                Icons.logout_rounded,
                color: AppColors.error,
                size: 20,
              ),
            )
          else
            OutlinedButton.icon(
              key: const Key('admin_topbar_logout_button'),
              onPressed: onLogout,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: BorderSide(color: AppColors.error.withValues(alpha: 0.45)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 16),
              label: Text(
                'Logout',
                style: semiBoldTextStyle(
                  fontSize: fontSize12,
                  color: AppColors.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
