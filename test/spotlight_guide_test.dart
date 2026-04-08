import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotlight_guide/spotlight_guide.dart';

Widget _testApp({required Widget child}) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  group('HighlightShape', () {
    test('has 4 values', () {
      expect(HighlightShape.values.length, 4);
    });
  });

  group('TooltipPosition', () {
    test('has 5 values', () {
      expect(TooltipPosition.values.length, 5);
    });
  });

  group('GuideStep', () {
    test('default values are correct', () {
      final key = GlobalKey();
      final step = GuideStep(targetKey: key, title: 'Test');
      expect(step.highlightShape, HighlightShape.roundedRect);
      expect(step.highlightBorderRadius, 8.0);
      expect(step.tooltipPosition, TooltipPosition.auto);
      expect(step.dismissible, true);
      expect(step.title, 'Test');
      expect(step.description, isNull);
      expect(step.customContent, isNull);
    });

    test('copyWith works', () {
      final key = GlobalKey();
      final step = GuideStep(targetKey: key, title: 'A');
      final copied = step.copyWith(title: 'B', dismissible: false);
      expect(copied.title, 'B');
      expect(copied.dismissible, false);
      expect(copied.targetKey, key);
    });
  });

  group('GuideStyle', () {
    test('default values', () {
      const style = GuideStyle();
      expect(style.overlayOpacity, 0.6);
      expect(style.tooltipBorderRadius, 12.0);
      expect(style.showStepIndicator, true);
      expect(style.showSkipButton, true);
      expect(style.showNextButton, true);
      expect(style.nextButtonText, '下一步');
      expect(style.skipButtonText, '跳过');
      expect(style.finishButtonText, '完成');
      expect(style.pulseAnimation, true);
    });

    test('copyWith preserves values', () {
      const style = GuideStyle();
      final copied = style.copyWith(overlayOpacity: 0.8, nextButtonText: 'Next');
      expect(copied.overlayOpacity, 0.8);
      expect(copied.nextButtonText, 'Next');
      expect(copied.skipButtonText, '跳过');
    });

    test('effectiveTitleStyle', () {
      const style = GuideStyle();
      expect(style.effectiveTitleStyle.fontWeight, FontWeight.bold);
    });

    test('effectiveDescriptionStyle', () {
      const style = GuideStyle();
      expect(style.effectiveDescriptionStyle.fontSize, 14);
    });
  });

  group('SpotlightController', () {
    test('initial state', () {
      final controller = SpotlightController(steps: []);
      expect(controller.isActive, false);
      expect(controller.currentStep, 0);
      expect(controller.totalSteps, 0);
      controller.dispose();
    });

    test('does not start with empty steps', () {
      final controller = SpotlightController(steps: []);
      // Cannot start without a real BuildContext in tests, but verify state
      expect(controller.isActive, false);
      controller.dispose();
    });

    test('next/previous/skip do nothing when not active', () {
      final key = GlobalKey();
      final controller = SpotlightController(
        steps: [GuideStep(targetKey: key)],
      );
      controller.next();
      expect(controller.currentStep, 0);
      controller.previous();
      expect(controller.currentStep, 0);
      controller.skip();
      expect(controller.isActive, false);
      controller.dispose();
    });
  });

  group('TooltipWidget', () {
    testWidgets('renders title and description', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(_testApp(
        child: TooltipWidget(
          step: GuideStep(targetKey: key, title: 'Hello', description: 'World'),
          style: const GuideStyle(),
          currentIndex: 0,
          totalSteps: 3,
          resolvedPosition: TooltipPosition.bottom,
          highlightRect: const Rect.fromLTWH(100, 100, 200, 50),
          screenSize: const Size(400, 800),
          onNext: () {},
          onSkip: () {},
        ),
      ));

      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('World'), findsOneWidget);
      expect(find.text('1 / 3'), findsOneWidget);
    });

    testWidgets('shows skip button for non-last step', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(_testApp(
        child: TooltipWidget(
          step: GuideStep(targetKey: key, title: 'T'),
          style: const GuideStyle(),
          currentIndex: 0,
          totalSteps: 2,
          resolvedPosition: TooltipPosition.bottom,
          highlightRect: const Rect.fromLTWH(100, 100, 200, 50),
          screenSize: const Size(400, 800),
          onNext: () {},
          onSkip: () {},
        ),
      ));

      expect(find.text('跳过'), findsOneWidget);
      expect(find.text('下一步'), findsOneWidget);
    });

    testWidgets('shows finish button for last step', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(_testApp(
        child: TooltipWidget(
          step: GuideStep(targetKey: key, title: 'Last'),
          style: const GuideStyle(),
          currentIndex: 2,
          totalSteps: 3,
          resolvedPosition: TooltipPosition.bottom,
          highlightRect: const Rect.fromLTWH(100, 100, 200, 50),
          screenSize: const Size(400, 800),
          onNext: () {},
          onSkip: () {},
        ),
      ));

      expect(find.text('完成'), findsOneWidget);
      expect(find.text('跳过'), findsNothing);
    });

    testWidgets('hides skip button when configured', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(_testApp(
        child: TooltipWidget(
          step: GuideStep(targetKey: key, title: 'T'),
          style: const GuideStyle(showSkipButton: false),
          currentIndex: 0,
          totalSteps: 2,
          resolvedPosition: TooltipPosition.bottom,
          highlightRect: const Rect.fromLTWH(100, 100, 200, 50),
          screenSize: const Size(400, 800),
          onNext: () {},
          onSkip: () {},
        ),
      ));

      expect(find.text('跳过'), findsNothing);
    });

    testWidgets('hides step indicator when configured', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(_testApp(
        child: TooltipWidget(
          step: GuideStep(targetKey: key, title: 'T'),
          style: const GuideStyle(showStepIndicator: false),
          currentIndex: 0,
          totalSteps: 3,
          resolvedPosition: TooltipPosition.bottom,
          highlightRect: const Rect.fromLTWH(100, 100, 200, 50),
          screenSize: const Size(400, 800),
          onNext: () {},
          onSkip: () {},
        ),
      ));

      expect(find.text('1 / 3'), findsNothing);
    });

    testWidgets('custom content overrides default', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(_testApp(
        child: TooltipWidget(
          step: GuideStep(
            targetKey: key,
            title: 'Hidden',
            customContent: (next, skip) => const Text('Custom'),
          ),
          style: const GuideStyle(),
          currentIndex: 0,
          totalSteps: 1,
          resolvedPosition: TooltipPosition.bottom,
          highlightRect: const Rect.fromLTWH(100, 100, 200, 50),
          screenSize: const Size(400, 800),
          onNext: () {},
          onSkip: () {},
        ),
      ));

      expect(find.text('Custom'), findsOneWidget);
      expect(find.text('Hidden'), findsNothing);
    });

    testWidgets('next button tap calls onNext', (tester) async {
      var called = false;
      final key = GlobalKey();
      await tester.pumpWidget(_testApp(
        child: TooltipWidget(
          step: GuideStep(targetKey: key, title: 'T'),
          style: const GuideStyle(),
          currentIndex: 0,
          totalSteps: 2,
          resolvedPosition: TooltipPosition.bottom,
          highlightRect: const Rect.fromLTWH(100, 100, 200, 50),
          screenSize: const Size(400, 800),
          onNext: () => called = true,
          onSkip: () {},
        ),
      ));

      await tester.tap(find.text('下一步'));
      expect(called, true);
    });

    testWidgets('skip button tap calls onSkip', (tester) async {
      var called = false;
      final key = GlobalKey();
      await tester.pumpWidget(_testApp(
        child: TooltipWidget(
          step: GuideStep(targetKey: key, title: 'T'),
          style: const GuideStyle(),
          currentIndex: 0,
          totalSteps: 2,
          resolvedPosition: TooltipPosition.bottom,
          highlightRect: const Rect.fromLTWH(100, 100, 200, 50),
          screenSize: const Size(400, 800),
          onNext: () {},
          onSkip: () => called = true,
        ),
      ));

      await tester.tap(find.text('跳过'));
      expect(called, true);
    });
  });

  group('ArrowPainter', () {
    test('shouldRepaint returns true for different color', () {
      const p1 = ArrowPainter(color: Colors.red, direction: TooltipPosition.bottom);
      const p2 = ArrowPainter(color: Colors.blue, direction: TooltipPosition.bottom);
      expect(p1.shouldRepaint(p2), true);
    });

    test('shouldRepaint returns false for same values', () {
      const p1 = ArrowPainter(color: Colors.red, direction: TooltipPosition.bottom);
      const p2 = ArrowPainter(color: Colors.red, direction: TooltipPosition.bottom);
      expect(p1.shouldRepaint(p2), false);
    });
  });

  group('SpotlightPainter', () {
    test('shouldRepaint detects changes', () {
      final p1 = SpotlightPainter(
        overlayColor: Colors.black54,
        highlightRect: const Rect.fromLTWH(0, 0, 100, 100),
        highlightShape: HighlightShape.circle,
        borderRadius: 8,
      );
      final p2 = SpotlightPainter(
        overlayColor: Colors.black54,
        highlightRect: const Rect.fromLTWH(50, 50, 100, 100),
        highlightShape: HighlightShape.circle,
        borderRadius: 8,
      );
      expect(p1.shouldRepaint(p2), true);
    });

    test('shouldRepaint returns false for identical', () {
      final p1 = SpotlightPainter(
        overlayColor: Colors.black54,
        highlightRect: const Rect.fromLTWH(0, 0, 100, 100),
        highlightShape: HighlightShape.roundedRect,
        borderRadius: 8,
      );
      final p2 = SpotlightPainter(
        overlayColor: Colors.black54,
        highlightRect: const Rect.fromLTWH(0, 0, 100, 100),
        highlightShape: HighlightShape.roundedRect,
        borderRadius: 8,
      );
      expect(p1.shouldRepaint(p2), false);
    });
  });
}
