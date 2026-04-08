import 'package:flutter/material.dart';
import 'guide_step.dart';

/// 聚光灯绘制器 — 在蒙层上"挖洞"实现高亮
class SpotlightPainter extends CustomPainter {
  SpotlightPainter({
    required this.overlayColor,
    required this.highlightRect,
    required this.highlightShape,
    required this.borderRadius,
    this.pulseScale = 1.0,
  });

  final Color overlayColor;
  final Rect highlightRect;
  final HighlightShape highlightShape;
  final double borderRadius;
  final double pulseScale;

  @override
  void paint(Canvas canvas, Size size) {
    final fullRect = Offset.zero & size;
    final overlayPath = Path()..addRect(fullRect);

    final scaledRect = _applyScale(highlightRect, pulseScale);
    final holePath = _buildHolePath(scaledRect);

    final combined = Path.combine(PathOperation.difference, overlayPath, holePath);
    final paint = Paint()..color = overlayColor;

    canvas.drawPath(combined, paint);
  }

  Rect _applyScale(Rect rect, double scale) {
    if (scale == 1.0) return rect;
    final center = rect.center;
    final newWidth = rect.width * scale;
    final newHeight = rect.height * scale;
    return Rect.fromCenter(center: center, width: newWidth, height: newHeight);
  }

  Path _buildHolePath(Rect rect) {
    switch (highlightShape) {
      case HighlightShape.circle:
        final radius = rect.longestSide / 2;
        return Path()..addOval(Rect.fromCenter(center: rect.center, width: radius * 2, height: radius * 2));
      case HighlightShape.rect:
        return Path()..addRect(rect);
      case HighlightShape.roundedRect:
        return Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(borderRadius)));
      case HighlightShape.oval:
        return Path()..addOval(rect);
    }
  }

  @override
  bool shouldRepaint(covariant SpotlightPainter oldDelegate) {
    return oldDelegate.overlayColor != overlayColor ||
        oldDelegate.highlightRect != highlightRect ||
        oldDelegate.highlightShape != highlightShape ||
        oldDelegate.borderRadius != borderRadius ||
        oldDelegate.pulseScale != pulseScale;
  }
}
