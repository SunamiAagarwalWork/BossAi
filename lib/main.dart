import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'core/constants/app_content.dart';
import 'core/scroll/scroll_engine.dart';
import 'core/theme/app_theme.dart';
import 'painters/ambient_glow_painter.dart';
import 'sections/about_section.dart';
import 'sections/contact_section.dart';
import 'sections/hero_section.dart';
import 'sections/problem_section.dart';
import 'sections/services_section.dart';
import 'sections/three_layers_section.dart';
import 'sections/why_bossai_section.dart';
import 'utils/responsive.dart';
import 'widgets/left_timeline_rail.dart';
import 'widgets/section_measurer.dart';
import 'widgets/sticky_navbar.dart';

void main() {
  runApp(const BossAiApp());
}

class BossAiApp extends StatelessWidget {
  const BossAiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BossAi — AI & Data Intelligence for Pharma & Life Sciences',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme(),
      home: const BossAiHomePage(),
    );
  }
}

class BossAiHomePage extends StatefulWidget {
  const BossAiHomePage({super.key});

  @override
  State<BossAiHomePage> createState() => _BossAiHomePageState();
}

class _BossAiHomePageState extends State<BossAiHomePage>
    with TickerProviderStateMixin {
  late final ScrollEngine _scrollEngine;
  final Map<SectionId, double> _sectionHeights = {};

  @override
  void initState() {
    super.initState();
    _scrollEngine = ScrollEngine(vsync: this)..attach();
  }

  @override
  void dispose() {
    _scrollEngine.dispose();
    super.dispose();
  }

  void _onSectionMeasured(SectionId id, double height) {
    if (!mounted) return;
    final prev = _sectionHeights[id];
    if (prev != null && (prev - height).abs() < 0.5) return;
    _sectionHeights[id] = height;
    _recomputeBounds();
  }

  void _recomputeBounds() {
    var cursor = 0.0;
    for (final id in SectionId.values) {
      final h = _sectionHeights[id] ?? 0.0;
      _scrollEngine.registerBounds(id, cursor, h);
      cursor += h;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isMobile = Responsive.isMobile(context);
    final viewportHeight = math.max(640.0, size.height);

    _scrollEngine.updateEnvironment(
      viewportHeight: viewportHeight,
      disableAnimations: disableAnimations,
    );

    return Scaffold(
      body: Stack(
        children: [
          // 1. Full-screen ambient radial glow + upward-traveling vertical white streaks
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _scrollEngine,
                builder: (context, _) {
                  return CustomPaint(
                    size: Size.infinite,
                    painter: AmbientGlowAndBeamsPainter(
                      scrollOffset: _scrollEngine.smoothedOffset,
                      overallProgress: _scrollEngine.overallProgress,
                      scrollVelocity: _scrollEngine.scrollVelocity,
                      isMobile: isMobile,
                      disableAnimations: disableAnimations,
                    ),
                  );
                },
              ),
            ),
          ),

          // 2. Scrollable 7-section page
          SingleChildScrollView(
            controller: _scrollEngine.scrollController,
            physics: const ClampingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionSizeReporter(
                  onSizeChanged: (s) =>
                      _onSectionMeasured(SectionId.hero, s.height),
                  child: HeroSection(
                    scrollEngine: _scrollEngine,
                    viewportHeight: viewportHeight,
                    onTalkToUs: () =>
                        _scrollEngine.scrollToSection(SectionId.contact),
                    onOurSolutions: () =>
                        _scrollEngine.scrollToSection(SectionId.threeLayers),
                  ),
                ),
                SectionSizeReporter(
                  onSizeChanged: (s) =>
                      _onSectionMeasured(SectionId.problem, s.height),
                  child: ProblemSection(
                    scrollEngine: _scrollEngine,
                    minHeight: viewportHeight,
                  ),
                ),
                SectionSizeReporter(
                  onSizeChanged: (s) =>
                      _onSectionMeasured(SectionId.threeLayers, s.height),
                  child: ThreeLayersSection(
                    scrollEngine: _scrollEngine,
                    viewportHeight: viewportHeight,
                  ),
                ),
                SectionSizeReporter(
                  onSizeChanged: (s) =>
                      _onSectionMeasured(SectionId.services, s.height),
                  child: ServicesSection(
                    scrollEngine: _scrollEngine,
                    minHeight: viewportHeight,
                  ),
                ),
                SectionSizeReporter(
                  onSizeChanged: (s) =>
                      _onSectionMeasured(SectionId.whyBossAi, s.height),
                  child: WhyBossAiSection(
                    scrollEngine: _scrollEngine,
                    minHeight: viewportHeight,
                  ),
                ),
                SectionSizeReporter(
                  onSizeChanged: (s) =>
                      _onSectionMeasured(SectionId.about, s.height),
                  child: AboutSection(
                    scrollEngine: _scrollEngine,
                    minHeight: viewportHeight,
                  ),
                ),
                SectionSizeReporter(
                  onSizeChanged: (s) =>
                      _onSectionMeasured(SectionId.contact, s.height),
                  child: ContactSection(
                    scrollEngine: _scrollEngine,
                    minHeight: viewportHeight,
                    onBackToTop: () =>
                        _scrollEngine.scrollToSection(SectionId.hero),
                  ),
                ),
              ],
            ),
          ),

          // 3. Left-edge vertical sparkle timeline rail
          if (!isMobile)
            Positioned(
              left: 12,
              top: 0,
              bottom: 0,
              child: AnimatedBuilder(
                animation: _scrollEngine,
                builder: (context, _) {
                  final layerP =
                      _scrollEngine.progressFor(SectionId.threeLayers);
                  final inLayers = layerP > 0.01 && layerP < 0.99;
                  final overall = _scrollEngine.hasScrollDimensions
                      ? _scrollEngine.overallProgress
                      : 0.0;
                  return LeftTimelineRail(
                    overallProgress: overall,
                    layerProgress: layerP,
                    inThreeLayers: inLayers,
                  );
                },
              ),
            ),

          // 4. Sticky transparent -> frosted glass navbar
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: StickyNavbar(
              scrollEngine: _scrollEngine,
              onSelectSection: _scrollEngine.scrollToSection,
            ),
          ),
        ],
      ),
    );
  }
}
