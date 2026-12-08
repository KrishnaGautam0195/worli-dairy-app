import 'package:flutter/material.dart';

import '../../../../../core/utils/font_sizes.dart';
import '../../../../../core/utils/text_styles.dart';
import '../../../../../core/widgets/base_text.dart';
import '../../../models/admin_dashboard_models.dart';

/// Displays Draft or Locked demand sheet badge using [AdminDemandStatus].
class DemandStatusBadge extends StatelessWidget {
  const DemandStatusBadge({
    super.key,
    required this.status,
  });

  final AdminDemandStatus status;

  @override
  Widget build(BuildContext context) {
    final isLocked = status == AdminDemandStatus.locked;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: status.color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLocked ? Icons.lock_rounded : Icons.edit_calendar_rounded,
            size: 14,
            color: status.color,
          ),
          const SizedBox(width: 6),
          BaseText(
            value: status.label,
            showTranslation: false,
            style: boldTextStyle(
              fontSize: fontSize11,
              color: status.color,
            ),
          ),
        ],
      ),
    );
  }
}
