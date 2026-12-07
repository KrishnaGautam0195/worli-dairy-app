import 'package:flutter/material.dart';

class AppCheckBox extends StatelessWidget {
  final bool isSelected;
  final Function(bool? value)? onChanged;
  const AppCheckBox({super.key, this.isSelected = false, this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Checkbox(
      value: isSelected,
      activeColor: Theme.of(context).primaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5),
      ),
      side: BorderSide(
        color: Theme.of(context).primaryColor,
        width: 1.5,
      ), onChanged: onChanged,
    );
  }
}
