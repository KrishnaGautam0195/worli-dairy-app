import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import '../widgets/admin_dashboard_widgets.dart';
import 'admin_dashboard_controller.dart';

class AdminDashboardScreen extends GetView<AdminDashboardController> {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => AdminLayout(
        activeSection: AdminNavSection.dashboard,
        isSidebarCollapsed: controller.isSidebarCollapsed.value,
        onToggleSidebarCollapse: controller.toggleSidebarCollapse,
        onSelectSection: controller.navigateToSection,
        child: _buildDashboardOverview(context),
      ),
    );
  }

  Widget _buildDashboardOverview(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isDesktop = width >= 960;
        final isMobile = width < 640;

        return SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16 : 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1320),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AdminSummaryMetricsGrid(
                    metrics: controller.summaryMetrics,
                    isMobile: isMobile,
                    isDesktop: isDesktop,
                  ),
                  const SizedBox(height: 16),
                  AdminQuickActionsCard(
                    onNavigate: controller.navigateToSection,
                  ),
                  const SizedBox(height: 16),
                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 7,
                          child: AdminTodaysDeliveryOverviewCard(
                            routes: controller.routeSummaries,
                            isMobile: false,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          flex: 5,
                          child: AdminTomorrowDemandPreviewCard(
                            items: controller.tomorrowDemand,
                            isMobile: false,
                            onViewFullDemandSheet: () => controller
                                .navigateToSection(AdminNavSection.demand),
                          ),
                        ),
                      ],
                    )
                  else ...[
                    AdminTodaysDeliveryOverviewCard(
                      routes: controller.routeSummaries,
                      isMobile: isMobile,
                    ),
                    const SizedBox(height: 16),
                    AdminTomorrowDemandPreviewCard(
                      items: controller.tomorrowDemand,
                      isMobile: isMobile,
                      onViewFullDemandSheet: () =>
                          controller.navigateToSection(AdminNavSection.demand),
                    ),
                  ],
                  const SizedBox(height: 16),
                  AdminRecentActivityCard(
                    activities: controller.recentActivities,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
