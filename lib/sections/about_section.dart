import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_content.dart';
import '../core/scroll/scroll_engine.dart';
import '../utils/math_utils.dart';
import '../utils/responsive.dart';
import '../widgets/glass_card.dart';

/// Section 6: About & Founder — Mr. Naresh Kumar, Jaipur, India, Team 2–10.
class AboutSection extends StatelessWidget {
  const AboutSection({
    super.key,
    required this.scrollEngine,
    required this.minHeight,
  });

  final ScrollEngine scrollEngine;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final device = Responsive.of(context);
    final isMobile = device == DeviceClass.mobile;
    final theme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: Responsive.sectionPadding(context),
      child: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: Responsive.maxContentWidth),
          child: AnimatedBuilder(
            animation: scrollEngine,
            builder: (context, _) {
              final progress = scrollEngine.progressFor(SectionId.about);
              final orbit = scrollEngine.transitProgressFor(SectionId.about);
              final fadeT = MathUtils.remap(progress, 0.0, 0.55);

              final copy = Opacity(
                opacity: fadeT,
                child: Transform.translate(
                  offset: Offset(0, (1 - fadeT) * 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppContent.aboutEyebrow,
                        style: theme.labelMedium?.copyWith(
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        AppContent.aboutHeading,
                        style: theme.displayMedium?.copyWith(
                          fontSize: isMobile ? 32 : 44,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        AppContent.aboutVision,
                        style: theme.bodyLarge,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        AppContent.aboutSecondary,
                        style: theme.bodyMedium,
                      ),
                      const SizedBox(height: 28),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _InfoPill(
                            icon: Icons.location_on_outlined,
                            label: AppContent.location,
                          ),
                          _InfoPill(
                            icon: Icons.groups_outlined,
                            label: AppContent.teamSize,
                          ),
                          _InfoPill(
                            icon: Icons.biotech_outlined,
                            label: 'Pharma & Life Sciences',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );

              final founderCard = Opacity(
                opacity: fadeT,
                child: GlassCard(
                  hoverGlow: !isMobile,
                  reduceBlur: isMobile,
                  padding: EdgeInsets.all(isMobile ? 24 : 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Geometric scroll-driven white orbital emblem
                      RepaintBoundary(
                        child: SizedBox(
                          height: 130,
                          width: double.infinity,
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: _FounderOrbitPainter(progress: orbit),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        AppContent.founderTitle.toUpperCase(),
                        style: theme.labelMedium?.copyWith(
                          color: AppColors.accent,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppContent.founderName,
                        style: theme.headlineMedium?.copyWith(
                          fontSize: 28,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '“Our goal is simple: give pharmaceutical and life-science teams clean, trustworthy data foundations and AI tools they can verify down to the source.”',
                        style: theme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 18),
                      const Divider(color: AppColors.borderSubtle),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 16,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Headquartered in ${AppContent.location}',
                              style: theme.bodyMedium?.copyWith(
                                fontSize: 13.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );

              if (isMobile) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    copy,
                    const SizedBox(height: 28),
                    founderCard,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 6, child: copy),
                  const SizedBox(width: 56),
                  Expanded(flex: 5, child: founderCard),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: const Color(0x10FFFFFF),
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.pureWhite),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
          ),
        ],
      ),
    );
  }
}

class _FounderOrbitPainter extends CustomPainter {
  _FounderOrbitPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final r1 = size.height * 0.36;
    final r2 = size.height * 0.24;
    final angle = progress * math.pi * 1.4;

    canvas.drawCircle(
      center,
      r1 * 1.15,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0x226C63FF),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: center, radius: r1 * 1.15)),
    );

    canvas.drawCircle(
      center,
      r1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = const Color(0x36FFFFFF),
    );
    canvas.drawCircle(
      center,
      r2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = const Color(0x55FFFFFF),
    );

    // Orbiting white nodes
    for (var i = 0; i < 3; i++) {
      final a = angle + i * (math.pi * 2 / 3);
      final p = Offset(
        center.dx + math.cos(a) * r1,
        center.dy + math.sin(a) * r1,
      );
      canvas.drawCircle(
        p,
        5,
        Paint()
          ..color = const Color(0x44FFFFFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(p, 2.5, Paint()..color = AppColors.pureWhite);
    }

    // Center white core
    canvas.drawCircle(
      center,
      14,
      Paint()
        ..color = const Color(0x33FFFFFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(center, 6.5, Paint()..color = AppColors.pureWhite);
  }

  @override
  bool shouldRepaint(covariant _FounderOrbitPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
