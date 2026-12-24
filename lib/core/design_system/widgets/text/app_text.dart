import 'package:flutter/material.dart';
import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';

@immutable
class AppText extends StatelessWidget {
  const AppText(
    this.data, {
    super.key,
    this.style,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.fontWeight,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.textDirection,
    this.softWrap,
    this.textScaler,
  });

  final String data;

  final TextStyle? style;

  final Color? color;

  final FontWeight? fontWeight;

  final double? fontSize;

  final double? height;

  final double? letterSpacing;

  final TextAlign? textAlign;

  final int? maxLines;

  final TextOverflow? overflow;

  final TextDirection? textDirection;

  final bool? softWrap;

  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) {
    final baseStyle = style ?? AppTextStyles.bodyMedium;
    final hasOverrides = color != null ||
        fontWeight != null ||
        fontSize != null ||
        height != null ||
        letterSpacing != null ||
        baseStyle.color == null;
    final textStyle = hasOverrides
        ? baseStyle.copyWith(
            color: color ?? baseStyle.color ?? AppColors.textPrimary,
            fontWeight: fontWeight,
            fontSize: fontSize,
            height: height,
            letterSpacing: letterSpacing,
          )
        : baseStyle;
    return Text(
      data,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      textDirection: textDirection,
      softWrap: softWrap,
      textScaler: textScaler,
      style: textStyle,
    );
  }
}
