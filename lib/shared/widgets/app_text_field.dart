import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

/// Reusable themed text field used across form pages (add address, help
/// center, auth). Supports two visual modes controlled by [borderStyle]:
///
/// - [AppTextFieldBorder.outline] — visible outline border (default). Used in
///   address and help-center forms where the background contrasts with the field.
/// - [AppTextFieldBorder.filled] — no visible border side; a fill colour
///   provides the visual distinction. Used in auth pages (login / sign-up).
enum AppTextFieldBorder { outline, filled }

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final bool isDark;
  final int maxLines;
  final int? maxLength;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final AutovalidateMode autovalidateMode;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final AppTextFieldBorder borderStyle;
  /// Custom fill colour. Defaults to theme-appropriate colour when null.
  final Color? fillColor;
  /// Custom border/focus colour. Defaults to [AppColors.primary].
  final Color? focusColor;
  /// Custom icon colour for hint/prefix/suffix. Defaults to theme muted colour.
  final Color? iconColor;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.isDark,
    this.maxLines = 1,
    this.maxLength,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.enabled = true,
    this.onChanged,
    this.borderStyle = AppTextFieldBorder.outline,
    this.fillColor,
    this.focusColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveFillColor = fillColor ??
        (isDark ? const Color(0xFF1E293B) : Colors.white);

    final effectiveFocusColor = focusColor ?? AppColors.primary;

    final effectiveIconColor = iconColor ??
        (isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8));

    final outlineBorderSide = BorderSide(
      color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
    );

    final InputDecoration decoration;

    if (borderStyle == AppTextFieldBorder.filled) {
      // Auth-page style: no visible border, only fill + focused highlight
      decoration = InputDecoration(
        errorMaxLines: 2,
        hintText: hint,
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: effectiveIconColor,
        ),
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: effectiveFillColor,
        counterText: maxLength != null ? '' : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: effectiveFocusColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 16.h,
        ),
      );
    } else {
      // Form-page style: outlined border with label above the field
      decoration = InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.bodyLarge.copyWith(
          color: effectiveIconColor,
        ),
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: effectiveFillColor,
        counterText: maxLength != null ? '' : null,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical: 16.h,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: outlineBorderSide,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: outlineBorderSide,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: effectiveFocusColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      );
    }

    final labelColor = isDark
        ? const Color(0xFFCBD5E1)
        : const Color(0xFF475569);

    final textColor = isDark
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF141B2B);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label above the field (same pattern used in both form and auth pages)
        Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color: labelColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          validator: validator,
          autovalidateMode: autovalidateMode,
          maxLines: maxLines,
          maxLength: maxLength,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          obscureText: obscureText,
          enabled: enabled,
          onChanged: onChanged,
          style: AppTextStyles.bodyMedium.copyWith(color: textColor),
          decoration: decoration,
        ),
      ],
    );
  }
}
