import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/routes/app_routes.dart';
import '../../admin_navigation/admin_layout.dart';
import '../../models/admin_dashboard_models.dart';
import 'admin_dashboard_widgets.dart';

/// Shared responsive placeholder scaffold rendered inside [AdminLayout]
/// for Admin routes not yet implemented.
class AdminSectionPlaceholderPage extends StatelessWidget {
  const AdminSectionPlaceholderPage({
    super.key,
    required this.section,
  });

  final AdminNavSection section;

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      activeSection: section,
      child: AdminModulePlaceholderView(
        section: section,
        onBackToDashboard: () => Get.offAllNamed(AppRoutes.adminDashboard),
      ),
    );
  }
}
