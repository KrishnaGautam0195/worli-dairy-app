import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/font_sizes.dart';
import '../../../core/utils/text_styles.dart';
import '../../../core/widgets/base_text.dart';
import '../models/admin_dashboard_models.dart';
import '../presentation/widgets/worli_dairy_logo.dart';

/// Responsive sidebar navigation widget for Worli Dairy Admin Web.
class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    super.key,
    required this.activeSection,
    required this.isCollapsed,
    required this.showCollapseButton,
    required this.onToggleCollapse,
    required this.onSelectSection,
    required this.onLogout,
  });

  final AdminNavSection activeSection;
  final bool isCollapsed;
  final bool showCollapseButton;
  final VoidCallback onToggleCollapse;
  final ValueChanged<AdminNavSection> onSelectSection;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final primarySections = AdminNavSection.primarySections;
    final optionalSections = AdminNavSection.optionalSections;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            isCollapsed ? 10 : 16,
            18,
            isCollapsed ? 10 : 12,
            14,
          ),
          child: Row(
            mainAxisAlignment: isCollapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: [
              const WorliDairyLogo(
                key: Key('admin_sidebar_logo'),
                size: 40,
                borderRadius: 11,
                padding: 5,
                backgroundColor: AppColors.surface,
                borderColor: AppColors.accent,
              ),
              if (!isCollapsed) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BaseText(
                        value: 'Worli Dairy',
                        showTranslation: false,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: boldTextStyle(
                          fontSize: fontSize16,
                          color: AppColors.surface,
                        ),
                      ),
                      BaseText(
                        value: 'Admin Web Console',
                        showTranslation: false,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: regularTextStyle(
                          fontSize: fontSize11,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (showCollapseButton && !isCollapsed)
                IconButton(
                  key: const Key('admin_sidebar_collapse_toggle'),
                  tooltip: 'Collapse sidebar',
                  onPressed: onToggleCollapse,
                  icon: const Icon(
                    Icons.chevron_left_rounded,
                    color: AppColors.surface,
                  ),
                ),
            ],
          ),
        ),
        if (showCollapseButton && isCollapsed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: IconButton(
              key: const Key('admin_sidebar_collapse_toggle'),
              tooltip: 'Expand sidebar',
              onPressed: onToggleCollapse,
              icon: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.surface,
              ),
            ),
          ),
        Divider(
          height: 1,
          color: AppColors.surface.withValues(alpha: 0.14),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            children: [
              ...primarySections.map(_buildNavItem),
              if (optionalSections.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 12, 8, 6),
                  child: isCollapsed
                      ? Divider(
                          height: 1,
                          color: AppColors.surface.withValues(alpha: 0.2),
                        )
                      : BaseText(
                          value: 'ANALYTICS & OPERATIONS',
                          showTranslation: false,
                          style: boldTextStyle(
                            fontSize: fontSize10,
                            color: AppColors.surface.withValues(alpha: 0.58),
                          ),
                        ),
                ),
                ...optionalSections.map(_buildNavItem),
              ],
            ],
          ),
        ),
        Divider(
          height: 1,
          color: AppColors.surface.withValues(alpha: 0.14),
        ),
        Padding(
          padding: const EdgeInsets.all(10),
          child: InkWell(
            key: const Key('admin_sidebar_logout_button'),
            onTap: onLogout,
            borderRadius: BorderRadius.circular(11),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: isCollapsed ? 0 : 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Row(
                mainAxisAlignment: isCollapsed
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.logout_rounded,
                    size: 19,
                    color: AppColors.accent,
                  ),
                  if (!isCollapsed) ...[
                    const SizedBox(width: 10),
                    BaseText(
                      value: 'Logout',
                      showTranslation: false,
                      style: semiBoldTextStyle(
                        fontSize: fontSize13,
                        color: AppColors.surface,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(AdminNavSection section) {
    final isSelected = section == activeSection;
    final tile = InkWell(
      key: Key('admin_nav_${section.name}'),
      onTap: () => onSelectSection(section),
      borderRadius: BorderRadius.circular(11),
      child: Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: EdgeInsets.symmetric(
          horizontal: isCollapsed ? 0 : 12,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisAlignment: isCollapsed
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            Icon(
              isSelected ? section.activeIcon : section.icon,
              size: 20,
              color: isSelected
                  ? AppColors.textPrimary
                  : AppColors.surface.withValues(alpha: 0.88),
            ),
            if (!isCollapsed) ...[
              const SizedBox(width: 11),
              Expanded(
                child: BaseText(
                  value: section.label,
                  showTranslation: false,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: isSelected
                      ? boldTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.textPrimary,
                        )
                      : mediumTextStyle(
                          fontSize: fontSize13,
                          color: AppColors.surface.withValues(alpha: 0.9),
                        ),
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return isCollapsed ? Tooltip(message: section.label, child: tile) : tile;
  }
}
