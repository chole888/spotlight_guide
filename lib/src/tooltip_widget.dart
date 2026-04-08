import 'package:flutter/material.dart';
import 'guide_step.dart';
import 'guide_style.dart';

/// 工具提示组件 — 显示引导文字、按钮和箭头
class TooltipWidget extends StatelessWidget {
  const TooltipWidget({
    super.key,
    required this.step,
    required this.style,
    required this.currentIndex,
    required this.totalSteps,
    required this.resolvedPosition,
    required this.highlightRect,
    required this.screenSize,
    required this.onNext,
    required this.onSkip,
  });

  final GuideStep step;
  final GuideStyle style;
  final int currentIndex;
  final int totalSteps;
  final TooltipPosition resolvedPosition;
  final Rect highlightRect;
  final Size screenSize;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  bool get _isLastStep => currentIndex == totalSteps - 1;

  @override
  Widget build(BuildContext context) {
    final content = step.customContent != null
        ? step.customContent!(onNext, onSkip)
        : _buildDefaultContent();

    return Container(
      constraints: BoxConstraints(maxWidth: style.tooltipMaxWidth),
      decoration: BoxDecoration(
        color: style.tooltipBackgroundColor,
        borderRadius: BorderRadius.circular(style.tooltipBorderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: style.tooltipPadding,
      child: content,
    );
  }

  Widget _buildDefaultContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (step.title != null) ...[
          Text(step.title!, style: style.effectiveTitleStyle),
          const SizedBox(height: 6),
        ],
        if (step.description != null)
          Text(step.description!, style: style.effectiveDescriptionStyle),
        const SizedBox(height: 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (style.showStepIndicator) ...[
              Text(
                '${currentIndex + 1} / $totalSteps',
                style: TextStyle(
                  fontSize: 12,
                  color: style.tooltipTextColor.withValues(alpha: 0.5),
                ),
              ),
              const Spacer(),
            ],
            if (style.showSkipButton && !_isLastStep) ...[
              if (!style.showStepIndicator) const Spacer(),
              GestureDetector(
                onTap: onSkip,
                child: Text(
                  style.skipButtonText,
                  style: TextStyle(
                    fontSize: 14,
                    color: style.tooltipTextColor.withValues(alpha: 0.5),
                  ),
                ),
              ),
              const SizedBox(width: 16),
            ],
            if (style.showNextButton) ...[
              if (!style.showStepIndicator && !style.showSkipButton) const Spacer(),
              GestureDetector(
                onTap: onNext,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _isLastStep ? style.finishButtonText : style.nextButtonText,
                    style: const TextStyle(fontSize: 14, color: Colors.white),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// 箭头绘制器
class ArrowPainter extends CustomPainter {
  const ArrowPainter({
    required this.color,
    required this.direction,
  });

  final Color color;
  final TooltipPosition direction;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    switch (direction) {
      case TooltipPosition.bottom:
        path.moveTo(0, size.height);
        path.lineTo(size.width / 2, 0);
        path.lineTo(size.width, size.height);
        break;
      case TooltipPosition.top:
        path.moveTo(0, 0);
        path.lineTo(size.width / 2, size.height);
        path.lineTo(size.width, 0);
        break;
      case TooltipPosition.right:
        path.moveTo(size.width, 0);
        path.lineTo(0, size.height / 2);
        path.lineTo(size.width, size.height);
        break;
      case TooltipPosition.left:
        path.moveTo(0, 0);
        path.lineTo(size.width, size.height / 2);
        path.lineTo(0, size.height);
        break;
      case TooltipPosition.auto:
        break;
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant ArrowPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.direction != direction;
  }
}
