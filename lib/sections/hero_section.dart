import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_content.dart';
import '../core/scroll/scroll_engine.dart';
import '../painters/hero_field_painter.dart';
import '../utils/responsive.dart';
import '../widgets/glow_button.dart';

/// Section 1: Full-viewport Hero with scroll-driven white particle constellation.
class HeroSection extends StatefulWidget {
  const HeroSection({
    super.key,
    required this.scrollEngine,
    required this.viewportHeight,
    required this.onTalkToUs,
    required this.onOurSolutions,
  });

  final ScrollEngine scrollEngine;
  final double viewportHeight;
  final VoidCallback onTalkToUs;
  final VoidCallback onOurSolutions;

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;
  Offset? _pointerNormalized;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations && _ambientController.isAnimating) {
      _ambientController.stop();
    } else if (!disableAnimations && !_ambientController.isAnimating) {
      _ambientController.repeat();
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final device = Responsive.of(context);
    final isMobile = device == DeviceClass.mobile;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final theme = Theme.of(context).textTheme;

    return SizedBox(
      width: double.infinity,
      height: widget.viewportHeight < 640 ? 640 : widget.viewportHeight,
      child: MouseRegion(
        onHover: isMobile
            ? null
            : (event) {
                final box = context.findRenderObject() as RenderBox?;
                if (box == null || !box.hasSize) return;
                setState(() {
                  _pointerNormalized = Offset(
                    (event.localPosition.dx / box.size.width).clamp(0.0, 1.0),
                    (event.localPosition.dy / box.size.height).clamp(0.0, 1.0),
                  );
                });
              },
        onExit: (_) => setState(() => _pointerNormalized = null),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Particle & constellation layer
            RepaintBoundary(
              child: AnimatedBuilder(
                animation: Listenable.merge([
                  widget.scrollEngine,
                  _ambientController,
                ]),
                builder: (context, _) {
                  final progress =
                      widget.scrollEngine.progressFor(SectionId.hero);
                  return CustomPaint(
                    size: Size.infinite,
                    painter: HeroFieldPainter(
                      scrollProgress: progress,
                      ambientTick: _ambientController.value,
                      particleCount: Responsive.heroParticleCount(device),
                      pointerNormalized: _pointerNormalized,
                      disableAnimations: disableAnimations,
                    ),
                  );
                },
              ),
            ),

            // Content column
            Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: Responsive.maxContentWidth),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 24 : 72,
                  ),
                  child: AnimatedBuilder(
                    animation: widget.scrollEngine,
                    builder: (context, child) {
                      final p = widget.scrollEngine.progressFor(SectionId.hero);
                      final opacity =
                          disableAnimations ? 1.0 : (1.0 - p * 1.15).clamp(0.0, 1.0);
                      final shiftY = disableAnimations ? 0.0 : -p * 42.0;
                      return Opacity(
                        opacity: opacity,
                        child: Transform.translate(
                          offset: Offset(0, shiftY),
                          child: child,
                        ),
                      );
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 48),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: const Color(0x14FFFFFF),
                            border: Border.all(color: AppColors.borderSubtle),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.pureWhite,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xAAFFFFFF),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  AppContent.heroEyebrow,
                                  style: theme.labelMedium?.copyWith(
                                    fontSize: 11,
                                    color: AppColors.textPrimary,
                                    letterSpacing: 1.8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 780),
                          child: Text(
                            AppContent.heroHeadline,
                            style: theme.displayLarge?.copyWith(
                              fontSize: isMobile
                                  ? 38
                                  : (device == DeviceClass.tablet ? 52 : 66),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: Text(
                            AppContent.heroSubheadline,
                            style: theme.bodyLarge?.copyWith(
                              fontSize: isMobile ? 15.5 : 17.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        Wrap(
                          spacing: 16,
                          runSpacing: 14,
                          children: [
                            GlowButton(
                              label: AppContent.heroPrimaryCta,
                              icon: Icons.arrow_forward_rounded,
                              onPressed: widget.onTalkToUs,
                              primary: true,
                            ),
                            GlowButton(
                              label: AppContent.heroSecondaryCta,
                              onPressed: widget.onOurSolutions,
                              primary: false,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Bottom scroll indicator
            Positioned(
              left: 0,
              right: 0,
              bottom: 28,
              child: AnimatedBuilder(
                animation: widget.scrollEngine,
                builder: (context, child) {
                  final p = widget.scrollEngine.progressFor(SectionId.hero);
                  return Opacity(
                    opacity: (1.0 - p * 4.0).clamp(0.0, 1.0),
                    child: child,
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'SCROLL TO EXPLORE',
                      style: theme.labelMedium?.copyWith(
                        fontSize: 10.5,
                        letterSpacing: 2.2,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 1,
                      height: 32,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.pureWhite,
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
