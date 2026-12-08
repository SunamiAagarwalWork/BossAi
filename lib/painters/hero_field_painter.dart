import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../utils/math_utils.dart';

/// White particle and constellation line field for the Hero section.
/// Driven primarily by [scrollProgress] (particles drift upward and morph into
/// vertical light trails as the user scrolls down), blended with subtle [ambientTick].
class HeroFieldPainter extends CustomPainter {
  HeroFieldPainter({
    required this.scrollProgress,
    required this.ambientTick,
    required this.particleCount,
    required this.pointerNormalized,
    required this.disableAnimations,
  });

  final double scrollProgress;
  final double ambientTick;
  final int particleCount;
  final Offset? pointerNormalized;
  final bool disableAnimations;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.65, size.height * 0.48);

    // Subtle soft white & indigo orbital bloom behind the constellation
    final haloShader = const RadialGradient(
      colors: [
        Color(0x16FFFFFF),
        Color(0x146C63FF),
        Colors.transparent,
      ],
      stops: [0.0, 0.45, 1.0],
    ).createShader(
      Rect.fromCircle(center: center, radius: size.shortestSide * 0.48),
    );
    canvas.drawCircle(
      center,
      size.shortestSide * 0.48,
      Paint()..shader = haloShader,
    );

    final nodes = <Offset>[];
    final driftPhase = disableAnimations ? 0.0 : ambientTick * math.pi * 2;
    final upwardShift = disableAnimations ? 0.0 : scrollProgress * size.height * 0.35;

    for (var i = 0; i < particleCount; i++) {
      final bx = MathUtils.seededUnit(i * 13 + 5);
      final by = MathUtils.seededUnit(i * 31 + 11);
      final orbitR = 6.0 + MathUtils.seededUnit(i * 7 + 19) * 14.0;
      final speed = (i.isEven ? 1.0 : -1.0) * (0.6 + (i % 4) * 0.25);

      var x = size.width * (0.06 + bx * 0.88) +
          math.cos(driftPhase * speed + i) * orbitR;
      var y = (size.height * (0.08 + by * 0.84) +
              math.sin(driftPhase * speed + i * 0.7) * orbitR -
              upwardShift * (0.5 + bx * 0.6)) %
          (size.height + 40);
      if (y < -20) y += size.height + 40;

      // Subtle pointer repulsion/attraction on desktop hover
      if (!disableAnimations && pointerNormalized != null) {
        final pointer = Offset(
          pointerNormalized!.dx * size.width,
          pointerNormalized!.dy * size.height,
        );
        final diff = Offset(x, y) - pointer;
        final dist = diff.distance;
        if (dist > 1 && dist < 160) {
          final push = (1.0 - dist / 160.0) * 16.0;
          x += (diff.dx / dist) * push;
          y += (diff.dy / dist) * push;
        }
      }

      nodes.add(Offset(x, y));
    }

    // Draw delicate white constellation links
    final maxLinkDist = size.width < 600 ? 110.0 : 155.0;
    final linkPaint = Paint()
      ..strokeWidth = 0.85
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < nodes.length; i++) {
      for (var j = i + 1; j < nodes.length; j++) {
        final dist = (nodes[i] - nodes[j]).distance;
        if (dist < maxLinkDist) {
          final strength = (1.0 - dist / maxLinkDist) *
              (1.0 - scrollProgress * 0.55) *
              0.24;
          if (strength > 0.01) {
            linkPaint.color = AppColors.alpha(AppColors.pureWhite, strength);
            canvas.drawLine(nodes[i], nodes[j], linkPaint);
          }
        }
      }
    }

    // Draw crisp white particle cores + scroll-stretched vertical tail streaks
    final streakLength = disableAnimations ? 0.0 : scrollProgress * 46.0;
    for (var i = 0; i < nodes.length; i++) {
      final p = nodes[i];
      final radius = 1.2 + MathUtils.seededUnit(i * 43) * 1.9;
      final alpha = 0.45 + MathUtils.seededUnit(i * 59) * 0.5;

      if (streakLength > 2.0) {
        final streakPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.alpha(AppColors.pureWhite, alpha * 0.85),
              Colors.transparent,
            ],
          ).createShader(Rect.fromLTWH(p.dx - 1, p.dy, 2, streakLength))
          ..strokeWidth = radius * 0.7;
        canvas.drawLine(p, Offset(p.dx, p.dy + streakLength), streakPaint);
      }

      if (i % 5 == 0) {
        canvas.drawCircle(
          p,
          radius * 3.0,
          Paint()
            ..color = AppColors.alpha(AppColors.pureWhite, 0.20)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
      }

      canvas.drawCircle(
        p,
        radius,
        Paint()..color = AppColors.alpha(AppColors.pureWhite, alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant HeroFieldPainter oldDelegate) =>
      oldDelegate.scrollProgress != scrollProgress ||
      oldDelegate.ambientTick != ambientTick ||
      oldDelegate.particleCount != particleCount ||
      oldDelegate.pointerNormalized != pointerNormalized ||
      oldDelegate.disableAnimations != disableAnimations;
}
