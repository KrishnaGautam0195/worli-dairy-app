import 'package:flutter/material.dart';

class IndicatorsView extends StatelessWidget {
  final int count;
  final int selectedIndex;
  final double? height;
  final double? width;
  final double? activeWidth;
  final bool isFilledAll;
  final Color? activeColor;
  final Color? inactiveColor;
  final MainAxisAlignment mainAxisAlignment;
  final BoxShape shape;

  const IndicatorsView({
    super.key,
    required this.count,
    this.width,
    this.activeWidth,
    this.height,
    this.selectedIndex = 0,
    this.isFilledAll = false,
    this.activeColor,
    this.inactiveColor,
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.shape = BoxShape.circle,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveActiveColor =
        activeColor ?? Theme.of(context).secondaryHeaderColor;
    final effectiveInactiveColor =
        inactiveColor ?? Theme.of(context).unselectedWidgetColor;

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: mainAxisAlignment,
      children: List.generate(count, (index) {
        final isSelected = selectedIndex == index;
        final itemWidth = isSelected
            ? (activeWidth ?? width ?? 8)
            : (width ?? 8);
        final itemHeight = height ?? 8;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          height: itemHeight,
          width: itemWidth,
          decoration: BoxDecoration(
            color: isSelected
                ? effectiveActiveColor
                : (isFilledAll && index <= selectedIndex
                    ? effectiveActiveColor
                    : effectiveInactiveColor),
            shape: shape,
            borderRadius: shape == BoxShape.rectangle ? BorderRadius.circular(30) : null,
          ),
        );
      }),
    );
  }
}


