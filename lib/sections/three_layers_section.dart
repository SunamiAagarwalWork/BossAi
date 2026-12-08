import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_content.dart';
import '../core/scroll/scroll_engine.dart';
import '../painters/three_layers_painter.dart';
import '../utils/math_utils.dart';
import '../utils/responsive.dart';

/// Section 3: Pinned "Three Layers" storytelling experience.
///
/// Remains pinned in the viewport across a tall scroll runway while
/// `scrollEngine.progressFor(SectionId.threeLayers)` drives:
/// 1) Foundation (scattered data nodes + descending light beam + hub)
/// 2) Intelligence Layer (glass domain cards sliding & merging into "BossAi Knowledge")
/// 3) Agents & Applications (dashboard mockup, voice waveform pill, typewriter caption)
class ThreeLayersSection extends StatefulWidget {
  const ThreeLayersSection({
    super.key,
    required this.scrollEngine,
    required this.viewportHeight,
  });

  final ScrollEngine scrollEngine;
  final double viewportHeight;

  static double runwayHeight(double viewportHeight, bool isMobile) {
    final safeVh = math.max(640.0, viewportHeight);
    return safeVh * (isMobile ? 2.8 : 3.4);
  }

  @override
  State<ThreeLayersSection> createState() => _ThreeLayersSectionState();
}

class _ThreeLayersSectionState extends State<ThreeLayersSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations && _waveController.isAnimating) {
      _waveController.stop();
    } else if (!disableAnimations && !_waveController.isAnimating) {
      _waveController.repeat();
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final device = Responsive.of(context);
    final isMobile = device == DeviceClass.mobile;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final stageHeight = math.max(640.0, widget.viewportHeight);
    final totalHeight = ThreeLayersSection.runwayHeight(
      widget.viewportHeight,
      isMobile,
    );

    if (disableAnimations) {
      return _StaticReducedMotionFallback(stageHeight: stageHeight);
    }

    return SizedBox(
      width: double.infinity,
      height: totalHeight,
      child: AnimatedBuilder(
        animation: Listenable.merge([widget.scrollEngine, _waveController]),
        builder: (context, _) {
          final pinY =
              widget.scrollEngine.pinnedOffsetFor(SectionId.threeLayers);
          final progress =
              widget.scrollEngine.progressFor(SectionId.threeLayers);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: pinY,
                left: 0,
                right: 0,
                height: stageHeight,
                child: _PinnedStageContent(
                  progress: progress,
                  wavePhase: _waveController.value,
                  isMobile: isMobile,
                  device: device,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PinnedStageContent extends StatelessWidget {
  const _PinnedStageContent({
    required this.progress,
    required this.wavePhase,
    required this.isMobile,
    required this.device,
  });

  final double progress;
  final double wavePhase;
  final bool isMobile;
  final DeviceClass device;

  int get _activeIndex {
    if (progress < 0.34) return 0;
    if (progress < 0.68) return 1;
    return 2;
  }

  @override
  Widget build(BuildContext context) {
    final copyWidget = _LayerCopyColumn(
      progress: progress,
      activeIndex: _activeIndex,
      isMobile: isMobile,
      device: device,
    );

    final illustrationWidget = _LayerIllustrationStage(
      progress: progress,
      wavePhase: wavePhase,
      isMobile: isMobile,
    );

    return Center(
      child: ConstrainedBox(
        constraints:
            const BoxConstraints(maxWidth: Responsive.maxContentWidth),
        child: Padding(
          padding: EdgeInsets.only(
            left: isMobile ? 28 : 80,
            right: isMobile ? 20 : 56,
            top: isMobile ? 76 : 84,
            bottom: isMobile ? 24 : 36,
          ),
          child: isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    copyWidget,
                    const SizedBox(height: 16),
                    Expanded(child: illustrationWidget),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 5, child: copyWidget),
                    const SizedBox(width: 40),
                    Expanded(flex: 7, child: illustrationWidget),
                  ],
                ),
        ),
      ),
    );
  }
}

class _LayerCopyColumn extends StatelessWidget {
  const _LayerCopyColumn({
    required this.progress,
    required this.activeIndex,
    required this.isMobile,
    required this.device,
  });

  final double progress;
  final int activeIndex;
  final bool isMobile;
  final DeviceClass device;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final copy = AppContent.threeLayersCopy[activeIndex];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Step pills showing 01 / 02 / 03
        Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final isActive = i == activeIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: isActive
                    ? const Color(0x26FFFFFF)
                    : const Color(0x0AFFFFFF),
                border: Border.all(
                  color: isActive
                      ? AppColors.borderActive
                      : AppColors.borderSubtle,
                ),
              ),
              child: Text(
                '0${i + 1}',
                style: theme.labelMedium?.copyWith(
                  fontSize: 10.5,
                  letterSpacing: 1.2,
                  color: isActive
                      ? AppColors.pureWhite
                      : AppColors.textMuted,
                ),
              ),
            );
          }),
        ),
        SizedBox(height: isMobile ? 14 : 22),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 360),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Column(
            key: ValueKey(activeIndex),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                copy.eyebrow,
                style: theme.labelMedium?.copyWith(
                  color: AppColors.accent,
                  fontSize: 11.5,
                ),
              ),
              SizedBox(height: isMobile ? 8 : 12),
              Text(
                copy.heading,
                style: theme.displayMedium?.copyWith(
                  fontSize: isMobile
                      ? 28
                      : (device == DeviceClass.tablet ? 36 : 44),
                ),
              ),
              SizedBox(height: isMobile ? 10 : 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Text(
                  copy.body,
                  style: theme.bodyLarge?.copyWith(
                    fontSize: isMobile ? 14 : 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LayerIllustrationStage extends StatelessWidget {
  const _LayerIllustrationStage({
    required this.progress,
    required this.wavePhase,
    required this.isMobile,
  });

  final double progress;
  final double wavePhase;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    final w2 = MathUtils.bandWeight(progress, 0.28, 0.38, 0.62, 0.72);
    final w3 = MathUtils.bandWeight(progress, 0.62, 0.72, 0.98, 1.05);

    return RepaintBoundary(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            fit: StackFit.expand,
            children: [
              // Base CustomPainter for vertical beams, Layer 1 hub/nodes, Layer 2 curves
              CustomPaint(
                size: Size.infinite,
                painter: ThreeLayersBackdropPainter(
                  progress: progress,
                  ambientTick: wavePhase,
                  isMobile: isMobile,
                  disableAnimations: false,
                ),
              ),

              // Layer 2 Overlay: Glass domain cards sliding & merging into "BossAi Knowledge"
              if (w2 > 0.01)
                Opacity(
                  opacity: w2,
                  child: _MergingGlassCardsLayer(
                    progress: progress,
                    isMobile: isMobile,
                    stageSize: constraints.biggest,
                  ),
                ),

              // Layer 3 Overlay: Dashboard mockup + typewriter + voice waveform pill
              if (w3 > 0.01)
                Opacity(
                  opacity: w3,
                  child: _AgentsAndAppsLayer(
                    progress: progress,
                    wavePhase: wavePhase,
                    isMobile: isMobile,
                    stageSize: constraints.biggest,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Layer 3b: Five glass folder cards slide together and merge into
/// one glowing translucent glass pill labeled "BossAi Knowledge".
class _MergingGlassCardsLayer extends StatelessWidget {
  const _MergingGlassCardsLayer({
    required this.progress,
    required this.isMobile,
    required this.stageSize,
  });

  final double progress;
  final bool isMobile;
  final Size stageSize;

  @override
  Widget build(BuildContext context) {
    // Cards start spread out at p=0.34 and merge smoothly into center by p=0.56
    final mergeT = MathUtils.remap(progress, 0.35, 0.56);
    final pillGlow = MathUtils.remap(progress, 0.44, 0.60);
    final domains = AppContent.intelligenceDomains;
    final centerX = stageSize.width * 0.52;
    final centerY = stageSize.height * 0.48;
    final cardW = isMobile ? 74.0 : 104.0;
    final cardH = isMobile ? 54.0 : 72.0;
    final maxSpread = isMobile ? 130.0 : math.min(220.0, stageSize.width * 0.36);
    final pillWidth = isMobile ? 250.0 : 340.0;

    return Stack(
      children: [
        // Sliding folder-like glass cards
        ...List.generate(domains.length, (i) {
          final norm = (i / (domains.length - 1)) * 2 - 1; // -1 .. 1
          final spreadX = norm * maxSpread;
          final dockedX = norm * (pillWidth * 0.24);
          final dx = MathUtils.lerpDouble(spreadX, dockedX, mergeT);
          final dy = MathUtils.lerpDouble(
            (i.isEven ? -22.0 : 12.0),
            -26.0,
            mergeT,
          );
          final scale = MathUtils.lerpDouble(1.0, 0.86, mergeT);
          final tilt = MathUtils.lerpDouble(norm * 0.08, 0.0, mergeT);

          return Positioned(
            left: centerX + dx - cardW / 2,
            top: centerY + dy - cardH / 2,
            child: Transform.rotate(
              angle: tilt,
              child: Transform.scale(
                scale: scale,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: isMobile ? 6 : 12,
                      sigmaY: isMobile ? 6 : 12,
                    ),
                    child: Container(
                      width: cardW,
                      height: cardH,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0x2AFFFFFF),
                            Color(0x106C63FF),
                          ],
                        ),
                        border: Border.all(
                          color: AppColors.alpha(
                            AppColors.pureWhite,
                            0.25 + mergeT * 0.2,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 22,
                            height: 4,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              color: const Color(0x88FFFFFF),
                            ),
                          ),
                          Text(
                            domains[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: isMobile ? 10 : 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),

        // Merged glowing glass pill: "BossAi Knowledge"
        Positioned(
          left: centerX - pillWidth / 2,
          top: centerY - 2,
          child: Transform.scale(
            scale: 0.90 + pillGlow * 0.10,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: isMobile ? 8 : 16,
                  sigmaY: isMobile ? 8 : 16,
                ),
                child: Container(
                  width: pillWidth,
                  height: isMobile ? 54 : 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.alpha(
                            AppColors.pureWhite, 0.24 + pillGlow * 0.26),
                        AppColors.alpha(
                            AppColors.accent, 0.20 + pillGlow * 0.16),
                        AppColors.alpha(
                            AppColors.pureWhite, 0.18 + pillGlow * 0.22),
                      ],
                    ),
                    border: Border.all(
                      color: AppColors.alpha(
                          AppColors.pureWhite, 0.55 + pillGlow * 0.35),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.alpha(
                            AppColors.pureWhite, 0.22 * pillGlow),
                        blurRadius: 34,
                        spreadRadius: -2,
                      ),
                      BoxShadow(
                        color:
                            AppColors.alpha(AppColors.accent, 0.34 * pillGlow),
                        blurRadius: 42,
                        spreadRadius: -4,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.pureWhite,
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xCCFFFFFF),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        AppContent.knowledgePillLabel,
                        style: TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: isMobile ? 16 : 20,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Layer 3c: Dashboard UI mockup (line chart + donut chart + scanning beam)
/// above typewriter caption and voice/microphone pill with live waveform.
class _AgentsAndAppsLayer extends StatelessWidget {
  const _AgentsAndAppsLayer({
    required this.progress,
    required this.wavePhase,
    required this.isMobile,
    required this.stageSize,
  });

  final double progress;
  final double wavePhase;
  final bool isMobile;
  final Size stageSize;

  @override
  Widget build(BuildContext context) {
    final enterT = MathUtils.remap(progress, 0.64, 0.78);
    final chartT = MathUtils.remap(progress, 0.68, 0.90);
    final typeT = MathUtils.remap(progress, 0.72, 0.95, smooth: false);
    final scanPos = MathUtils.remap(progress, 0.70, 0.98, smooth: false);

    final fullPrompt = AppContent.typewriterPrompt;
    final visibleChars = (fullPrompt.length * typeT).round();
    final typed = fullPrompt.substring(0, visibleChars);

    final centerX = stageSize.width * 0.52;
    final windowW = math.min(isMobile ? 310.0 : 420.0, stageSize.width * 0.88);
    final windowH = isMobile ? 175.0 : 220.0;
    final pillW = math.min(isMobile ? 290.0 : 380.0, stageSize.width * 0.84);

    return Stack(
      children: [
        // 1. UI-Mockup Window (Dashboard with Line Chart + Donut Chart)
        Positioned(
          left: centerX - windowW / 2,
          top: stageSize.height * 0.08 + (1 - enterT) * 24,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: isMobile ? 6 : 12,
                sigmaY: isMobile ? 6 : 12,
              ),
              child: Container(
                width: windowW,
                height: windowH,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  color: const Color(0xCC0A0D20),
                  border: Border.all(color: AppColors.borderActive),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x30000000),
                      blurRadius: 30,
                      offset: Offset(0, 16),
                    ),
                    BoxShadow(
                      color: Color(0x226C63FF),
                      blurRadius: 40,
                      spreadRadius: -8,
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _dot(const Color(0xFFFF5F56)),
                            const SizedBox(width: 5),
                            _dot(const Color(0xFFFFBD2E)),
                            const SizedBox(width: 5),
                            _dot(const Color(0xFF27C93F)),
                            const SizedBox(width: 12),
                            const Text(
                              'Trial Intelligence Dashboard',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: Row(
                            children: [
                              // Line chart panel
                              Expanded(
                                flex: 6,
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: const Color(0x0DFFFFFF),
                                    border: Border.all(
                                      color: AppColors.borderSubtle,
                                    ),
                                  ),
                                  child: CustomPaint(
                                    painter: DashboardLineChartPainter(
                                      progress: chartT,
                                    ),
                                    size: Size.infinite,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Donut chart panel
                              Expanded(
                                flex: 4,
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: const Color(0x0DFFFFFF),
                                    border: Border.all(
                                      color: AppColors.borderSubtle,
                                    ),
                                  ),
                                  child: CustomPaint(
                                    painter: DashboardDonutChartPainter(
                                      progress: chartT,
                                    ),
                                    size: Size.infinite,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Horizontal glowing white scanning beam across dashboard
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 32 + scanPos * (windowH - 58),
                      child: Container(
                        height: 2,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Color(0xCCFFFFFF),
                              Colors.transparent,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0x88FFFFFF),
                              blurRadius: 12,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // 2. Typewriter caption below the dashboard window
        Positioned(
          left: centerX - windowW / 2,
          width: windowW,
          top: stageSize.height * 0.08 + windowH + 18,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  '$typed${visibleChars < fullPrompt.length ? '|' : ''}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: isMobile ? 12.5 : 14.5,
                    fontWeight: FontWeight.w400,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),

        // 3. Voice/Microphone Pill with live white waveform
        Positioned(
          left: centerX - pillW / 2,
          top: stageSize.height * 0.72,
          child: SizedBox(
            width: pillW,
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Waveform glass pill
                Positioned(
                  top: 22,
                  left: 0,
                  right: 0,
                  height: 46,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: isMobile ? 6 : 12,
                        sigmaY: isMobile ? 6 : 12,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0x286C63FF),
                              Color(0x33FFFFFF),
                              Color(0x28FFFFFF),
                            ],
                          ),
                          border: Border.all(color: AppColors.borderActive),
                        ),
                        child: CustomPaint(
                          size: Size.infinite,
                          painter: VoiceWaveformPainter(
                            phase: wavePhase,
                            intensity: 0.55 + enterT * 0.45,
                            disableAnimations: false,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Circular glowing microphone badge
                Positioned(
                  top: 0,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.pureWhite,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x88FFFFFF),
                          blurRadius: 18,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.mic_rounded,
                      color: AppColors.background,
                      size: 22,
                    ),
                  ),
                ),

                // White label pill overlapping bottom center
                Positioned(
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: AppColors.pureWhite,
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x44FFFFFF),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: const Text(
                      'BossAi Copilot',
                      style: TextStyle(
                        color: AppColors.background,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

/// Static fallback when MediaQuery.disableAnimations is enabled.
class _StaticReducedMotionFallback extends StatelessWidget {
  const _StaticReducedMotionFallback({required this.stageHeight});

  final double stageHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final isMobile = Responsive.isMobile(context);

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: stageHeight),
      padding: Responsive.sectionPadding(context),
      child: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: Responsive.maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('THREE LAYERS', style: theme.labelMedium),
              const SizedBox(height: 12),
              Text(
                'From raw lab systems to decision-ready agents.',
                style: theme.displayMedium?.copyWith(
                  fontSize: isMobile ? 30 : 42,
                ),
              ),
              const SizedBox(height: 32),
              ...AppContent.threeLayersCopy.map(
                (layer) => Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: AppColors.surfaceGlass,
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          layer.eyebrow,
                          style: theme.labelMedium?.copyWith(
                            color: AppColors.accent,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          layer.heading.replaceAll('\n', ' '),
                          style: theme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(layer.body, style: theme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
