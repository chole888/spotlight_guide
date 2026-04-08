import 'package:flutter/material.dart';
import 'guide_step.dart';
import 'guide_style.dart';
import 'spotlight_overlay.dart';

/// 引导流程控制器 — 管理引导的生命周期
class SpotlightController extends ChangeNotifier {
  SpotlightController({
    required this.steps,
    this.style = const GuideStyle(),
    this.onFinish,
    this.onSkip,
    this.onStepChanged,
  });

  final List<GuideStep> steps;
  final GuideStyle style;
  final VoidCallback? onFinish;
  final VoidCallback? onSkip;
  final ValueChanged<int>? onStepChanged;

  int _currentIndex = 0;
  bool _isActive = false;
  OverlayEntry? _overlayEntry;

  int get currentStep => _currentIndex;
  bool get isActive => _isActive;
  int get totalSteps => steps.length;

  /// 开始引导流程
  void start(BuildContext context) {
    if (_isActive || steps.isEmpty) return;
    _isActive = true;
    _currentIndex = 0;

    _overlayEntry = OverlayEntry(
      builder: (_) => SpotlightOverlayWidget(
        controller: this,
      ),
    );

    final overlay = Overlay.of(context);
    overlay.insert(_overlayEntry!);
    steps[_currentIndex].onStepShow?.call();
    notifyListeners();
  }

  /// 进入下一步
  void next() {
    if (!_isActive) return;
    if (_currentIndex >= steps.length - 1) {
      _finish();
      return;
    }
    _currentIndex++;
    onStepChanged?.call(_currentIndex);
    steps[_currentIndex].onStepShow?.call();
    notifyListeners();
  }

  /// 回到上一步
  void previous() {
    if (!_isActive || _currentIndex <= 0) return;
    _currentIndex--;
    onStepChanged?.call(_currentIndex);
    steps[_currentIndex].onStepShow?.call();
    notifyListeners();
  }

  /// 跳过引导
  void skip() {
    if (!_isActive) return;
    _removeOverlay();
    onSkip?.call();
  }

  void _finish() {
    _removeOverlay();
    onFinish?.call();
  }

  void _removeOverlay() {
    _isActive = false;
    final entry = _overlayEntry;
    _overlayEntry = null;
    entry?.remove();
    entry?.dispose();
    notifyListeners();
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  /// 便捷静态方法 — 快速显示引导，完成/跳过后自动 dispose
  static void show({
    required BuildContext context,
    required List<GuideStep> steps,
    GuideStyle style = const GuideStyle(),
    VoidCallback? onFinish,
    VoidCallback? onSkip,
    ValueChanged<int>? onStepChanged,
  }) {
    late final SpotlightController controller;
    controller = SpotlightController(
      steps: steps,
      style: style,
      onFinish: () {
        onFinish?.call();
        controller.dispose();
      },
      onSkip: () {
        onSkip?.call();
        controller.dispose();
      },
      onStepChanged: onStepChanged,
    );
    controller.start(context);
  }
}
