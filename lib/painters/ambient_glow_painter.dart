import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../utils/math_utils.dart';

/// Full-screen ambient background painter:
/// - Deep near-black navy (#05060F) canvas with subtle indigo/violet radial pools.
/// - Signature vertical white light streaks that travel UP the screen as the
///   user scrolls DOWN (and reverse smoothly when scrolling UP).
class AmbientGlowAndBeamsPainter extends CustomPainter {
  AmbientGlowAndBeamsPainter({
    required this.scrollOffset,
    required this.overallProgress,
    required this.scrollVelocity,
    required this.isMobile,
    required this.disableAnimations,
  });

  final double scrollOffset;
  final double overallProgress;
  final double scrollVelocity;
  final bool isMobile;
  final bool disableAnimations;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Base near-black navy background
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = AppColors.background,
    );

    // 2. Subtle drifting radial indigo/violet glow pools
    final drift = disableAnimations ? 0.25 : overallProgress;
    final pool1Center = Offset(
      size.width * (0.68 - drift * 0.14),
      size.height * (0.28 + math.sin(drift * math.pi) * 0.18),
    );
    final pool2Center = Offset(
      size.width * (0.28 + drift * 0.16),
      size.height * (0.76 - math.cos(drift * math.pi) * 0.12),
    );

    _drawRadialPool(
      canvas,
      center: pool1Center,
      radius: size.longestSide * 0.55,
      color: const Color(0x286C63FF),
    );
    _drawRadialPool(
      canvas,
      center: pool2Center,
      radius: size.longestSide * 0.48,
      color: const Color(0x1C3B2E8C),
    );

    if (disableAnimations) return;

    // 3. Signature upward-traveling vertical white streaks driven by scrollOffset.
    // As scrollOffset increases (user scrolls DOWN), streak Y decreases (moves UP).
    final streakCount = isMobile ? 6 : 12;
    final velocityBoost = (scrollVelocity.abs() / 1800.0).clamp(0.0, 1.0);

    for (var i = 0; i < streakCount; i++) {
      final seedX = MathUtils.seededUnit(i * 17 + 3);
      final speedFactor = 0.45 + MathUtils.seededUnit(i * 29 + 7) * 0.75;
      final baseLength =
          (isMobile ? 70.0 : 110.0) + MathUtils.seededUnit(i * 41) * 140.0;
      final length = baseLength * (1.0 + velocityBoost * 0.45);

      // Keep streaks largely in the right/center stage & margins for readability
      final x = size.width * (0.14 + seedX * 0.80);
      final loopHeight = size.height + length * 2.2;
      final phase = MathUtils.seededUnit(i * 53) * loopHeight;

      // Scroll DOWN => scrollOffset increases => y travels UPWARD
      final rawY = (phase - scrollOffset * speedFactor) % loopHeight;
      final tipY = (rawY < 0 ? rawY + loopHeight : rawY) - length * 0.4;
      final tailY = tipY + length;

      final alpha = 0.18 + velocityBoost * 0.34;
      final shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.alpha(AppColors.pureWhite, alpha),
          AppColors.alpha(AppColors.pureWhite, alpha * 0.35),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(x - 1, tipY, 2, length));

      canvas.drawLine(
        Offset(x, tipY),
        Offset(x, tailY),
        Paint()
          ..shader = shader
          ..strokeWidth = 1.15
          ..strokeCap = StrokeCap.round,
      );

      // Bright leading white node at the top tip of each upward streak
      canvas.drawCircle(
        Offset(x, tipY),
        3.6,
        Paint()
          ..color = AppColors.alpha(AppColors.pureWhite, alpha * 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(
        Offset(x, tipY),
        1.5,
        Paint()..color = AppColors.alpha(AppColors.pureWhite, alpha * 1.4),
      );
    }
  }

  void _drawRadialPool(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final shader = RadialGradient(
      colors: [
        color,
        AppColors.alpha(color, 0.08),
        Colors.transparent,
      ],
      stops: const [0.0, 0.45, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, Paint()..shader = shader);
  }

  @override
  bool shouldRepaint(covariant AmbientGlowAndBeamsPainter oldDelegate) =>
      oldDelegate.scrollOffset != scrollOffset ||
      oldDelegate.overallProgress != overallProgress ||
      oldDelegate.scrollVelocity != scrollVelocity ||
      oldDelegate.isMobile != isMobile ||
      oldDelegate.disableAnimations != disableAnimations;
}
