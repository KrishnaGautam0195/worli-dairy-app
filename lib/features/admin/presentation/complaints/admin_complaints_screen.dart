import 'package:flutter/material.dart';

import '../../models/admin_dashboard_models.dart';
import '../widgets/admin_section_placeholder_page.dart';

class AdminComplaintsScreen extends StatelessWidget {
  const AdminComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdminSectionPlaceholderPage(
      section: AdminNavSection.complaints,
    );
  }
}
