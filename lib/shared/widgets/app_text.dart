import 'package:flutter/material.dart';
import '../../core/theme/app_text_styles.dart';

/// A reusable text widget that maps directly to the typography definitions
/// in [AppTextStyles], drastically reducing boilerplate.
class AppText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final double? fontSize;
  final double? height;
  final FontWeight? fontWeight;
  final TextDecoration? decoration;

  const AppText(
    this.text, {
    super.key,
    required this.style,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.fontSize,
    this.height,
    this.fontWeight,
    this.decoration,
  });

  // Display
  factory AppText.displayLarge(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.displayLarge, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);
  factory AppText.displayMedium(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.displayMedium, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);

  // Headlines
  factory AppText.headlineLarge(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.headlineLarge, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);
  factory AppText.headlineMedium(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.headlineMedium, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);
  factory AppText.headlineSmall(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.headlineSmall, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);

  // Title
  factory AppText.titleLarge(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.titleLarge, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);
  factory AppText.titleMedium(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.titleMedium, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);

  // Body
  factory AppText.bodyLarge(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.bodyLarge, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);
  factory AppText.bodyMedium(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.bodyMedium, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);
  factory AppText.bodySmall(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.bodySmall, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);

  // Label
  factory AppText.labelLarge(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.labelLarge, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);
  factory AppText.labelMedium(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.labelMedium, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);
  factory AppText.labelSmall(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.labelSmall, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);

  // Price
  factory AppText.price(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.price, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);
  factory AppText.priceStrikethrough(String text, {Key? key, Color? color, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, double? fontSize, double? height, FontWeight? fontWeight, TextDecoration? decoration}) => AppText(text, key: key, style: AppTextStyles.priceStrikethrough, color: color, textAlign: textAlign, maxLines: maxLines, overflow: overflow, fontSize: fontSize, height: height, fontWeight: fontWeight, decoration: decoration);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: style.copyWith(
        color: color,
        fontSize: fontSize,
        height: height,
        fontWeight: fontWeight,
        decoration: decoration,
      ),
    );
  }
}
