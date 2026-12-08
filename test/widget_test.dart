import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bossai_web/core/constants/app_content.dart';
import 'package:bossai_web/core/scroll/scroll_engine.dart';
import 'package:bossai_web/main.dart';
import 'package:bossai_web/utils/math_utils.dart';
import 'package:bossai_web/utils/responsive.dart';

void main() {
  group('MathUtils & Responsive', () {
    test('remap clamps and interpolates cleanly', () {
      expect(MathUtils.remap(0.0, 0.2, 0.8), 0.0);
      expect(MathUtils.remap(1.0, 0.2, 0.8), 1.0);
      expect(MathUtils.remap(0.5, 0.2, 0.8), closeTo(0.5, 0.001));
    });

    test('bandWeight peaks between inEnd and outStart', () {
      expect(MathUtils.bandWeight(0.5, 0.1, 0.3, 0.7, 0.9), 1.0);
      expect(MathUtils.bandWeight(0.05, 0.1, 0.3, 0.7, 0.9), 0.0);
      expect(MathUtils.bandWeight(0.95, 0.1, 0.3, 0.7, 0.9), 0.0);
    });

    test('responsive breakpoints classify mobile, tablet, and desktop', () {
      expect(Responsive.fromWidth(390), DeviceClass.mobile);
      expect(Responsive.fromWidth(768), DeviceClass.tablet);
      expect(Responsive.fromWidth(1440), DeviceClass.desktop);
    });
  });

  group('BossAiApp smoke tests', () {
    testWidgets('renders Hero and core sections on desktop', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(const BossAiApp());
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('BossAi'), findsWidgets);
      expect(find.text('Talk to us'), findsWidgets);
      expect(find.text('Our solutions'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ScrollEngine guards maxScrollExtent before layout and scrolls cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final engine = ScrollEngine(vsync: tester);
      addTearDown(engine.dispose);

      expect(engine.hasScrollDimensions, isFalse);
      expect(engine.overallProgress, 0.0);
      await engine.scrollToSection(SectionId.services);

      await tester.pumpWidget(const BossAiApp());
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -600),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull);
    });

    testWidgets('respects reduced motion (disableAnimations)', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(
            size: Size(390, 844),
            disableAnimations: true,
          ),
          child: BossAiApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('THREE LAYERS'), findsOneWidget);
    });
  });
}
