import 'package:flutter/material.dart';

/// 引导组件的全局样式配置
@immutable
class GuideStyle {
  const GuideStyle({
    this.overlayColor = Colors.black,
    this.overlayOpacity = 0.6,
    this.animationDuration = const Duration(milliseconds: 350),
    this.animationCurve = Curves.easeInOut,
    this.tooltipBackgroundColor = Colors.white,
    this.tooltipTextColor = Colors.black87,
    this.tooltipBorderRadius = 12.0,
    this.tooltipPadding = const EdgeInsets.all(16),
    this.tooltipMaxWidth = 300.0,
    this.titleStyle,
    this.descriptionStyle,
    this.showStepIndicator = true,
    this.showSkipButton = true,
    this.showNextButton = true,
    this.nextButtonText = '下一步',
    this.skipButtonText = '跳过',
    this.finishButtonText = '完成',
    this.pulseAnimation = true,
    this.tooltipArrowSize = 10.0,
    this.tooltipSpacing = 12.0,
  });

  final Color overlayColor;
  final double overlayOpacity;
  final Duration animationDuration;
  final Curve animationCurve;
  final Color tooltipBackgroundColor;
  final Color tooltipTextColor;
  final double tooltipBorderRadius;
  final EdgeInsets tooltipPadding;
  final double tooltipMaxWidth;
  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;
  final bool showStepIndicator;
  final bool showSkipButton;
  final bool showNextButton;
  final String nextButtonText;
  final String skipButtonText;
  final String finishButtonText;
  final bool pulseAnimation;
  final double tooltipArrowSize;

  /// 提示与高亮区域之间的间距
  final double tooltipSpacing;

  TextStyle get effectiveTitleStyle =>
      titleStyle ??
      TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: tooltipTextColor,
      );

  TextStyle get effectiveDescriptionStyle =>
      descriptionStyle ??
      TextStyle(
        fontSize: 14,
        color: tooltipTextColor.withValues(alpha: 0.7),
      );

  GuideStyle copyWith({
    Color? overlayColor,
    double? overlayOpacity,
    Duration? animationDuration,
    Curve? animationCurve,
    Color? tooltipBackgroundColor,
    Color? tooltipTextColor,
    double? tooltipBorderRadius,
    EdgeInsets? tooltipPadding,
    double? tooltipMaxWidth,
    TextStyle? titleStyle,
    TextStyle? descriptionStyle,
    bool? showStepIndicator,
    bool? showSkipButton,
    bool? showNextButton,
    String? nextButtonText,
    String? skipButtonText,
    String? finishButtonText,
    bool? pulseAnimation,
    double? tooltipArrowSize,
    double? tooltipSpacing,
  }) {
    return GuideStyle(
      overlayColor: overlayColor ?? this.overlayColor,
      overlayOpacity: overlayOpacity ?? this.overlayOpacity,
      animationDuration: animationDuration ?? this.animationDuration,
      animationCurve: animationCurve ?? this.animationCurve,
      tooltipBackgroundColor: tooltipBackgroundColor ?? this.tooltipBackgroundColor,
      tooltipTextColor: tooltipTextColor ?? this.tooltipTextColor,
      tooltipBorderRadius: tooltipBorderRadius ?? this.tooltipBorderRadius,
      tooltipPadding: tooltipPadding ?? this.tooltipPadding,
      tooltipMaxWidth: tooltipMaxWidth ?? this.tooltipMaxWidth,
      titleStyle: titleStyle ?? this.titleStyle,
      descriptionStyle: descriptionStyle ?? this.descriptionStyle,
      showStepIndicator: showStepIndicator ?? this.showStepIndicator,
      showSkipButton: showSkipButton ?? this.showSkipButton,
      showNextButton: showNextButton ?? this.showNextButton,
      nextButtonText: nextButtonText ?? this.nextButtonText,
      skipButtonText: skipButtonText ?? this.skipButtonText,
      finishButtonText: finishButtonText ?? this.finishButtonText,
      pulseAnimation: pulseAnimation ?? this.pulseAnimation,
      tooltipArrowSize: tooltipArrowSize ?? this.tooltipArrowSize,
      tooltipSpacing: tooltipSpacing ?? this.tooltipSpacing,
    );
  }
}
