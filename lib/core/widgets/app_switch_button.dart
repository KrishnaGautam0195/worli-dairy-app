import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';

class AppSwitchButton extends StatelessWidget {
  final bool isSelected;
  final Function(bool value)? onChanged;
  const AppSwitchButton({super.key, this.isSelected = false, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 0.8,
      child: Switch(
          padding: EdgeInsets.zero,
          materialTapTargetSize: MaterialTapTargetSize.padded,
          activeTrackColor: Theme.of(context).secondaryHeaderColor,
          inactiveTrackColor: AppColors.black.withOpacity(0.3),
          inactiveThumbColor: AppColors.white,
          value: isSelected , onChanged: onChanged),
    );
  }
}
