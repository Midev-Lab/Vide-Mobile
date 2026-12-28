import 'package:flutter/material.dart';

import 'package:vide/theme.dart';

/// Styled text field for VIDE.
///
/// Wraps [TextField] with the app's radii, colours and text styles.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.hintText,
    this.labelText,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.errorText,
    this.maxLines = 1,
    this.autofocus = false,
    this.enabled = true,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.borderRadius,
    this.verticalContentPadding = AppSpacing.authInputVerticalPadding,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hintText;
  final String? labelText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? errorText;
  final int? maxLines;
  final bool autofocus;
  final bool enabled;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final BorderRadius? borderRadius;
  final double verticalContentPadding;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final radius = borderRadius ?? AppRadii.composer;

    return TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      onChanged: onChanged,
      maxLines: maxLines,
      autofocus: autofocus,
      enabled: enabled,
      autofillHints: autofillHints,
      textCapitalization: textCapitalization,
      style: AppTextStyles.uiBody.copyWith(color: colors.ink),
      cursorColor: colors.green,
      decoration: InputDecoration(
        hintText: hintText,
        labelText: labelText,
        errorText: errorText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        hintStyle: AppTextStyles.input.copyWith(color: colors.gray),
        labelStyle: AppTextStyles.label.copyWith(color: colors.gray),
        errorStyle: AppTextStyles.caption.copyWith(color: colors.error),
        filled: true,
        fillColor: colors.card,
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.green, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.line),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colors.error),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.authInputHorizontalPadding,
          vertical: verticalContentPadding,
        ),
      ),
    );
  }
}
