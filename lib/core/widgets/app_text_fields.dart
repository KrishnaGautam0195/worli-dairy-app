import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../constants/app_colors.dart';
import '../utils/font_sizes.dart';
import '../utils/text_styles.dart';
import 'base_text.dart';

class ViewForTextField extends StatelessWidget {
  final String? fieldLabel;
  final Widget child;
  const ViewForTextField({super.key, this.fieldLabel, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if(fieldLabel != null)
          BaseText(value: fieldLabel ?? "",style: regularTextStyle(fontSize: fontSize13)).marginOnly(bottom: 7),
        child
      ],
    );
  }
}


class AppTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? maxLines;
  final String validateText;
  final bool? isShowError;
  final bool? isShowSuccess;
  final Widget? prefixIcon;
  final BoxConstraints? prefixIconConstraints;
  final Widget? suffixIcon;
  final int textLengthLimit;
  final List<TextInputFormatter>? inputFormatters;
  final bool readOnly;
  final bool? filled;
  final Color? fillColor;
  final EdgeInsetsGeometry? contentPadding;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  const AppTextField({
    super.key,
    this.controller,
    this.hintText,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.validateText = "",
    this.isShowError,
    this.isShowSuccess,
    this.prefixIcon,
    this.prefixIconConstraints,
    this.suffixIcon,
    this.inputFormatters,
    this.readOnly = false,
    this.filled,
    this.fillColor,
    this.contentPadding,
    this.onChanged,
    this.onFieldSubmitted,
    this.textLengthLimit = 30,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: keyboardType,
      textInputAction: textInputAction ?? TextInputAction.next,
      textCapitalization: TextCapitalization.sentences,
      maxLines: maxLines,
      cursorColor: AppColors.primary,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      inputFormatters: [LengthLimitingTextInputFormatter(textLengthLimit), ...inputFormatters ?? []],
      decoration: InputDecoration(
        hintText: hintText ?? "",
        prefixIcon: prefixIcon,
        prefixIconConstraints: prefixIconConstraints,
        suffixIcon: suffixIcon,
        filled: filled ?? readOnly,
        fillColor: fillColor ?? AppColors.border,
        contentPadding: contentPadding,
        error: (validateText.isNotEmpty) ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon((isShowError ?? false) ? Icons.error_outline : Icons.check_circle,size: 20,color:  (isShowError ?? false) ? AppColors.error : (isShowSuccess ?? false) ? AppColors.success : null),
            const SizedBox(width: 5),
            Expanded(child: BaseText(value: validateText,style: regularTextStyle(fontSize: fontSize13,color:  (isShowError ?? false) ? AppColors.error : (isShowSuccess ?? false) ? AppColors.success : null),)),
          ],
        ).paddingOnly(top: 5) : null,
        errorBorder: (isShowError ?? false)
            ? OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.error, width: 1))
            : (isShowSuccess ?? false)
            ? const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: AppColors.success, width: 1))
            : null,
        focusedErrorBorder: (isShowError ?? false)
            ? OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.error, width: 1))
            : (isShowSuccess ?? false)
            ? const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12)), borderSide: BorderSide(color: AppColors.success, width: 1))
            : null,
      ),
    );
  }
}


class EmailTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final bool readOnly;
  const EmailTextField({super.key, this.controller, this.hintText,this.readOnly = false});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      inputFormatters: [LengthLimitingTextInputFormatter(30),FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z0-9.@#$&]"))],
      decoration: InputDecoration(
        hintText: hintText ?? "",
        filled: readOnly,
        fillColor: AppColors.border,
      ),
    );
  }
}

class PasswordTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String? hintText;

  const PasswordTextField({
    super.key,
    this.controller,
    this.hintText,
  });

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool obscureText = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: obscureText,
      obscuringCharacter: "*",
      textInputAction: TextInputAction.done,
      inputFormatters: [LengthLimitingTextInputFormatter(15),FilteringTextInputFormatter.deny(RegExp(r'\s')),],
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        hintText: widget.hintText ?? "",
        suffixIcon: GestureDetector(
          onTap: () {
            setState(() {
              obscureText = !obscureText;
            });
          },
          child: Icon(
            !obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: AppColors.secondaryText,
          ),
        ),
      ),
    );
  }
}

class DateTextField extends StatelessWidget {
  final String? hintText;
  final String? value;
  final int? maxLines;
  final BorderRadius? borderRadius;
  final DateTime? selectedDate;
  final Function? onChanged;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final Widget? suffixIcon;

  const DateTextField({
    super.key,
    this.hintText,
    this.value,
    this.maxLines,
    this.borderRadius,
    this.selectedDate,
    this.onChanged,
    this.firstDate,
    this.lastDate,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: TextEditingController(text: value != null ? DateFormat("dd/MM/yyyy").format(DateTime.parse(value!)) : ""),
      maxLines: maxLines,
      style: regularTextStyle(fontSize: fontSize14),
      readOnly: true,
      onTap: () async {
        final DateTime now = DateTime.now();
        // If selectedDate is in the past, use it as firstDate, otherwise use provided firstDate or now.
        DateTime effectiveFirstDate = firstDate ?? now;
        if (selectedDate != null && selectedDate!.isBefore(effectiveFirstDate)) {
          effectiveFirstDate = selectedDate!;
        }

        // initialDate must be >= firstDate and <= lastDate
        DateTime effectiveInitialDate = selectedDate ?? now;
        if (effectiveInitialDate.isBefore(effectiveFirstDate)) {
          effectiveInitialDate = effectiveFirstDate;
        }

        final DateTime limitLastDate = lastDate ?? DateTime(3000);
        if (effectiveInitialDate.isAfter(limitLastDate)) {
          effectiveInitialDate = limitLastDate;
        }

        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: effectiveInitialDate,
          lastDate: limitLastDate,
          firstDate: effectiveFirstDate,
          initialEntryMode: DatePickerEntryMode.calendarOnly
        );
        if (picked != null && picked != selectedDate) {
          if (onChanged != null) {
            onChanged!(DateFormat("yyyy-MM-dd").format(picked));
          }
        }
      },
      decoration: InputDecoration(
        hintText: (hintText ?? "DD/MM/YYYY").tr,
        suffixIcon: suffixIcon,
      ),
    );
  }
}