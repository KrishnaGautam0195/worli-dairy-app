import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/font_sizes.dart';
import '../../../core/utils/text_styles.dart';
import '../../../core/widgets/base_text.dart';
import '../authentication/admin_auth_service.dart';
import '../models/admin_dashboard_models.dart';
import 'admin_header.dart';
import 'admin_sidebar.dart';

/// Responsive viewport tiers for the Admin Web Console.
enum AdminViewportSize { desktop, tablet, mobile }

/// Reusable responsive Admin shell with URL-backed navigation, header, and logout.
class AdminLayout extends StatefulWidget {
  const AdminLayout({
    super.key,
    required this.activeSection,
    required this.child,
    this.isSidebarCollapsed,
    this.onSelectSection,
    this.onToggleSidebarCollapse,
    this.onLogout,
  });

  final AdminNavSection activeSection;
  final Widget child;
  final bool? isSidebarCollapsed;
  final ValueChanged<AdminNavSection>? onSelectSection;
  final VoidCallback? onToggleSidebarCollapse;
  final VoidCallback? onLogout;

  static AdminViewportSize viewportForWidth(double width) {
    if (width >= 1100) return AdminViewportSize.desktop;
    if (width >= 700) return AdminViewportSize.tablet;
    return AdminViewportSize.mobile;
  }

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _localCollapsed = false;

  bool get _effectiveCollapsed =>
      widget.isSidebarCollapsed ?? _localCollapsed;

  String get _adminEmail => Get.isRegistered<AdminMockAuthService>()
      ? Get.find<AdminMockAuthService>().adminEmail
      : AdminMockAuthService.demoEmail;

  void _handleToggleCollapse() {
    if (widget.onToggleSidebarCollapse != null) {
      widget.onToggleSidebarCollapse!();
    } else {
      setState(() => _localCollapsed = !_localCollapsed);
    }
  }

  void _handleSelectSection(AdminNavSection section) {
    if (widget.onSelectSection != null) {
      widget.onSelectSection!(section);
      return;
    }
    if (section == widget.activeSection) return;
    Get.toNamed(section.route);
  }

  void _handleLogout() {
    if (widget.onLogout != null) {
      widget.onLogout!();
      return;
    }

    Get.dialog<void>(
      AlertDialog(
        key: const Key('admin_logout_dialog'),
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: BaseText(
          value: 'Logout from Admin Console',
          showTranslation: false,
          style: boldTextStyle(
            fontSize: fontSize18,
            color: AppColors.textPrimary,
          ),
        ),
        content: BaseText(
          value:
              'Sign out of the Worli Dairy Admin Web session and return to the '
              'Admin Login screen?',
          showTranslation: false,
          style: regularTextStyle(
            fontSize: fontSize14,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            key: const Key('admin_logout_cancel_button'),
            onPressed: () => Get.back<void>(),
            child: Text(
              'Cancel',
              style: semiBoldTextStyle(
                fontSize: fontSize14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            key: const Key('admin_logout_confirm_button'),
            onPressed: () async {
              Get.back<void>();
              if (Get.isRegistered<AdminMockAuthService>()) {
                await Get.find<AdminMockAuthService>().logout();
              }
              Get.offAllNamed(AppRoutes.adminLogin);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Confirm',
              style: semiBoldTextStyle(
                fontSize: fontSize14,
                color: AppColors.surface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = AdminLayout.viewportForWidth(constraints.maxWidth);
        final isMobile = viewport == AdminViewportSize.mobile;
        final isTablet = viewport == AdminViewportSize.tablet;
        final isDesktop = viewport == AdminViewportSize.desktop;
        final sidebarCollapsed = isTablet && _effectiveCollapsed;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.background,
          drawer: isMobile
              ? Drawer(
                  key: const Key('admin_mobile_drawer'),
                  backgroundColor: AppColors.primary,
                  child: SafeArea(
                    child: AdminSidebar(
                      activeSection: widget.activeSection,
                      isCollapsed: false,
                      showCollapseButton: false,
                      onToggleCollapse: _handleToggleCollapse,
                      onSelectSection: (section) {
                        Navigator.of(context).pop();
                        _handleSelectSection(section);
                      },
                      onLogout: () {
                        Navigator.of(context).pop();
                        _handleLogout();
                      },
                    ),
                  ),
                )
              : null,
          body: SafeArea(
            child: Row(
              children: [
                if (!isMobile)
                  AnimatedContainer(
                    key: const Key('admin_desktop_tablet_sidebar'),
                    duration: const Duration(milliseconds: 180),
                    width: sidebarCollapsed ? 78 : 248,
                    color: AppColors.primary,
                    child: LayoutBuilder(
                      builder: (context, sidebarConstraints) {
                        final renderCollapsed =
                            sidebarCollapsed ||
                            sidebarConstraints.maxWidth < 190;
                        return AdminSidebar(
                          activeSection: widget.activeSection,
                          isCollapsed: renderCollapsed,
                          showCollapseButton: isTablet,
                          onToggleCollapse: _handleToggleCollapse,
                          onSelectSection: _handleSelectSection,
                          onLogout: _handleLogout,
                        );
                      },
                    ),
                  ),
                Expanded(
                  child: Column(
                    children: [
                      AdminHeader(
                        activeSection: widget.activeSection,
                        isMobile: isMobile,
                        isDesktop: isDesktop,
                        adminEmail: _adminEmail,
                        onOpenMobileDrawer: () =>
                            _scaffoldKey.currentState?.openDrawer(),
                        onBreadcrumbHomeTap: () =>
                            _handleSelectSection(AdminNavSection.dashboard),
                        onLogout: _handleLogout,
                      ),
                      Expanded(
                        child: Container(
                          color: AppColors.background,
                          child: widget.child,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
