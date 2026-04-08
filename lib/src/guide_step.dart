import 'package:flutter/material.dart';

/// 高亮区域形状
enum HighlightShape {
  /// 圆形
  circle,

  /// 矩形
  rect,

  /// 圆角矩形
  roundedRect,

  /// 椭圆
  oval,
}

/// 工具提示位置
enum TooltipPosition {
  /// 自动计算最佳位置
  auto,

  /// 上方
  top,

  /// 下方
  bottom,

  /// 左侧
  left,

  /// 右侧
  right,
}

/// 单个引导步骤的数据模型
@immutable
class GuideStep {
  const GuideStep({
    required this.targetKey,
    this.title,
    this.description,
    this.customContent,
    this.highlightShape = HighlightShape.roundedRect,
    this.highlightBorderRadius = 8.0,
    this.highlightPadding = const EdgeInsets.all(8),
    this.tooltipPosition = TooltipPosition.auto,
    this.onStepShow,
    this.dismissible = true,
  });

  /// 目标组件的 GlobalKey
  final GlobalKey targetKey;

  /// 标题文字
  final String? title;

  /// 描述文字
  final String? description;

  /// 完全自定义的提示内容，参数为 next 和 skip 回调
  final Widget Function(VoidCallback next, VoidCallback skip)? customContent;

  /// 高亮区域形状
  final HighlightShape highlightShape;

  /// 圆角矩形的圆角半径
  final double highlightBorderRadius;

  /// 高亮区域的额外内边距
  final EdgeInsets highlightPadding;

  /// 工具提示显示位置
  final TooltipPosition tooltipPosition;

  /// 当前步骤显示时的回调
  final VoidCallback? onStepShow;

  /// 点击蒙层是否可以进入下一步
  final bool dismissible;

  GuideStep copyWith({
    GlobalKey? targetKey,
    String? title,
    String? description,
    Widget Function(VoidCallback next, VoidCallback skip)? customContent,
    HighlightShape? highlightShape,
    double? highlightBorderRadius,
    EdgeInsets? highlightPadding,
    TooltipPosition? tooltipPosition,
    VoidCallback? onStepShow,
    bool? dismissible,
  }) {
    return GuideStep(
      targetKey: targetKey ?? this.targetKey,
      title: title ?? this.title,
      description: description ?? this.description,
      customContent: customContent ?? this.customContent,
      highlightShape: highlightShape ?? this.highlightShape,
      highlightBorderRadius: highlightBorderRadius ?? this.highlightBorderRadius,
      highlightPadding: highlightPadding ?? this.highlightPadding,
      tooltipPosition: tooltipPosition ?? this.tooltipPosition,
      onStepShow: onStepShow ?? this.onStepShow,
      dismissible: dismissible ?? this.dismissible,
    );
  }
}
