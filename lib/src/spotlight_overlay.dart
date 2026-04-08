import 'package:flutter/material.dart';
import 'guide_step.dart';
import 'guide_style.dart';
import 'spotlight_controller.dart';
import 'spotlight_painter.dart';
import 'tooltip_widget.dart';

/// 聚光灯蒙层核心组件 — 包含动画、绘制和提示
class SpotlightOverlayWidget extends StatefulWidget {
  const SpotlightOverlayWidget({
    super.key,
    required this.controller,
  });

  final SpotlightController controller;

  @override
  State<SpotlightOverlayWidget> createState() => _SpotlightOverlayWidgetState();
}

class _SpotlightOverlayWidgetState extends State<SpotlightOverlayWidget>
    with TickerProviderStateMixin {
  late AnimationController _transitionController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;

  Rect _currentHighlightRect = Rect.zero;
  Rect _targetHighlightRect = Rect.zero;

  @override
  void initState() {
    super.initState();
    final style = widget.controller.style;

    _transitionController = AnimationController(
      vsync: this,
      duration: style.animationDuration,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _transitionController,
      curve: style.animationCurve,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (style.pulseAnimation) {
      _pulseController.repeat(reverse: true);
    }

    widget.controller.addListener(_onControllerChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateHighlightRect(animate: false);
      _transitionController.forward();
    });
  }

  void _onControllerChanged() {
    if (!mounted) return;
    if (!widget.controller.isActive) return;
    _updateHighlightRect(animate: true);
  }

  void _updateHighlightRect({required bool animate}) {
    final step = widget.controller.steps[widget.controller.currentStep];
    final rect = _getTargetRect(step);
    if (rect == null) return;

    if (animate && _currentHighlightRect != Rect.zero) {
      _targetHighlightRect = rect;
      _transitionController.forward(from: 0);
    } else {
      _currentHighlightRect = rect;
      _targetHighlightRect = rect;
    }
    if (mounted) setState(() {});
  }

  Rect? _getTargetRect(GuideStep step) {
    final renderObject = step.targetKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return null;
    final offset = renderObject.localToGlobal(Offset.zero);
    final size = renderObject.size;
    final padding = step.highlightPadding;
    return Rect.fromLTWH(
      offset.dx - padding.left,
      offset.dy - padding.top,
      size.width + padding.left + padding.right,
      size.height + padding.top + padding.bottom,
    );
  }

  TooltipPosition _resolvePosition(GuideStep step, Rect targetRect, Size screenSize) {
    if (step.tooltipPosition != TooltipPosition.auto) {
      return step.tooltipPosition;
    }
    final style = widget.controller.style;
    final spaceAbove = targetRect.top;
    final spaceBelow = screenSize.height - targetRect.bottom;
    final spaceLeft = targetRect.left;
    final spaceRight = screenSize.width - targetRect.right;

    final minRequired = 120.0 + style.tooltipArrowSize + style.tooltipSpacing;

    if (spaceBelow >= minRequired) return TooltipPosition.bottom;
    if (spaceAbove >= minRequired) return TooltipPosition.top;
    if (spaceRight >= minRequired) return TooltipPosition.right;
    if (spaceLeft >= minRequired) return TooltipPosition.left;
    return TooltipPosition.bottom;
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _transitionController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.controller.isActive) return const SizedBox.shrink();

    final screenSize = MediaQuery.of(context).size;
    final style = widget.controller.style;
    final step = widget.controller.steps[widget.controller.currentStep];

    return AnimatedBuilder(
      animation: Listenable.merge([_transitionController, _pulseController]),
      builder: (context, _) {
        final t = _fadeAnimation.value;
        final lerpedRect = Rect.lerp(_currentHighlightRect, _targetHighlightRect, t) ??
            _targetHighlightRect;

        if (t == 1.0 && _currentHighlightRect != _targetHighlightRect) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _currentHighlightRect = _targetHighlightRect;
            }
          });
        }

        final pulseScale = style.pulseAnimation
            ? 1.0 + _pulseController.value * 0.04
            : 1.0;

        return Material(
          type: MaterialType.transparency,
          child: GestureDetector(
            onTap: step.dismissible ? widget.controller.next : null,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              children: [
                CustomPaint(
                  size: screenSize,
                  painter: SpotlightPainter(
                    overlayColor: style.overlayColor.withValues(
                      alpha: style.overlayOpacity * t.clamp(0.0, 1.0),
                    ),
                    highlightRect: lerpedRect,
                    highlightShape: step.highlightShape,
                    borderRadius: step.highlightBorderRadius,
                    pulseScale: pulseScale,
                  ),
                ),
                if (lerpedRect != Rect.zero)
                  _buildTooltip(step, lerpedRect, screenSize, t),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTooltip(GuideStep step, Rect highlightRect, Size screenSize, double opacity) {
    final style = widget.controller.style;
    final position = _resolvePosition(step, highlightRect, screenSize);
    final arrowSize = style.tooltipArrowSize;
    final spacing = style.tooltipSpacing;

    double? top, left, right, bottom;

    switch (position) {
      case TooltipPosition.bottom:
        top = highlightRect.bottom + spacing + arrowSize;
        left = (highlightRect.center.dx - style.tooltipMaxWidth / 2)
            .clamp(8.0, screenSize.width - style.tooltipMaxWidth - 8);
        break;
      case TooltipPosition.top:
        bottom = screenSize.height - highlightRect.top + spacing + arrowSize;
        left = (highlightRect.center.dx - style.tooltipMaxWidth / 2)
            .clamp(8.0, screenSize.width - style.tooltipMaxWidth - 8);
        break;
      case TooltipPosition.right:
        left = highlightRect.right + spacing + arrowSize;
        top = (highlightRect.center.dy - 40)
            .clamp(8.0, screenSize.height - 120);
        break;
      case TooltipPosition.left:
        right = screenSize.width - highlightRect.left + spacing + arrowSize;
        top = (highlightRect.center.dy - 40)
            .clamp(8.0, screenSize.height - 120);
        break;
      case TooltipPosition.auto:
        break;
    }

    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Opacity(
        opacity: opacity.clamp(0.0, 1.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (position == TooltipPosition.bottom)
              _buildArrow(arrowSize, position, highlightRect, style),
            if (position == TooltipPosition.right || position == TooltipPosition.left)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (position == TooltipPosition.right)
                    _buildArrow(arrowSize, position, highlightRect, style),
                  _buildTooltipContent(step),
                  if (position == TooltipPosition.left)
                    _buildArrow(arrowSize, position, highlightRect, style),
                ],
              )
            else
              _buildTooltipContent(step),
            if (position == TooltipPosition.top)
              _buildArrow(arrowSize, position, highlightRect, style),
          ],
        ),
      ),
    );
  }

  Widget _buildArrow(double size, TooltipPosition position, Rect highlightRect, GuideStyle style) {
    return SizedBox(
      width: (position == TooltipPosition.left || position == TooltipPosition.right) ? size : size * 2,
      height: (position == TooltipPosition.left || position == TooltipPosition.right) ? size * 2 : size,
      child: CustomPaint(
        painter: ArrowPainter(
          color: style.tooltipBackgroundColor,
          direction: position,
        ),
      ),
    );
  }

  Widget _buildTooltipContent(GuideStep step) {
    return TooltipWidget(
      step: step,
      style: widget.controller.style,
      currentIndex: widget.controller.currentStep,
      totalSteps: widget.controller.totalSteps,
      resolvedPosition: _resolvePosition(
        step,
        _targetHighlightRect,
        MediaQuery.of(context).size,
      ),
      highlightRect: _targetHighlightRect,
      screenSize: MediaQuery.of(context).size,
      onNext: widget.controller.next,
      onSkip: widget.controller.skip,
    );
  }
}
