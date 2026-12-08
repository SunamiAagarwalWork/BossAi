import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../utils/math_utils.dart';

/// Paints scattered, messy data nodes that progressively align into an
/// organized geometric lattice as [progress] goes from 0.0 -> 1.0.
class ProblemNodesPainter extends CustomPainter {
  ProblemNodesPainter({
    required this.progress,
    required this.nodeCount,
  });

  final double progress;
  final int nodeCount;

  @override
  void paint(Canvas canvas, Size size) {
    final t = MathUtils.smoothstep(progress);
    final cols = nodeCount <= 16 ? 4 : 6;
    final rows = (nodeCount / cols).ceil();

    final gridMarginX = size.width * 0.14;
    final gridMarginY = size.height * 0.18;
    final cellW = (size.width - gridMarginX * 2) / math.max(1, cols - 1);
    final cellH = (size.height - gridMarginY * 2) / math.max(1, rows - 1);

    final positions = <Offset>[];
    for (var i = 0; i < nodeCount; i++) {
      final col = i % cols;
      final row = i ~/ cols;
      final target = Offset(
        gridMarginX + col * cellW,
        gridMarginY + row * cellH,
      );

      // Chaotic initial offset
      final rx = (MathUtils.seededUnit(i * 19 + 3) - 0.5) * size.width * 0.65;
      final ry = (MathUtils.seededUnit(i * 23 + 9) - 0.5) * size.height * 0.65;
      final messy = Offset(
        (size.width * 0.5 + rx).clamp(24.0, size.width - 24.0),
        (size.height * 0.5 + ry).clamp(24.0, size.height - 24.0),
      );

      positions.add(MathUtils.lerpOffset(messy, target, t));
    }

    // Tangled lines at t=0 fading out while clean grid lines fade in at t=1
    final tangledAlpha = (1.0 - t) * 0.26;
    if (tangledAlpha > 0.01) {
      final messyPaint = Paint()
        ..color = AppColors.alpha(AppColors.pureWhite, tangledAlpha)
        ..strokeWidth = 0.85;
      for (var i = 0; i < positions.length; i++) {
        final next = (i * 5 + 3) % positions.length;
        canvas.drawLine(positions[i], positions[next], messyPaint);
      }
    }

    final cleanAlpha = t * 0.42;
    if (cleanAlpha > 0.01) {
      final cleanPaint = Paint()
        ..color = AppColors.alpha(AppColors.pureWhite, cleanAlpha)
        ..strokeWidth = 1.0;
      for (var i = 0; i < positions.length; i++) {
        final col = i % cols;
        final row = i ~/ cols;
        if (col + 1 < cols && i + 1 < positions.length) {
          canvas.drawLine(positions[i], positions[i + 1], cleanPaint);
        }
        if (row + 1 < rows && i + cols < positions.length) {
          canvas.drawLine(positions[i], positions[i + cols], cleanPaint);
        }
      }
    }

    // Subtle accent halo once organized
    if (t > 0.3) {
      final center = Offset(size.width * 0.5, size.height * 0.5);
      final glowShader = RadialGradient(
        colors: [
          AppColors.alpha(AppColors.accent, 0.18 * t),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(center: center, radius: size.shortestSide * 0.42),
      );
      canvas.drawCircle(
        center,
        size.shortestSide * 0.42,
        Paint()..shader = glowShader,
      );
    }

    // Draw nodes
    for (var i = 0; i < positions.length; i++) {
      final p = positions[i];
      final radius = 2.4 + (1.0 - t) * MathUtils.seededUnit(i * 11) * 2.2;
      canvas.drawCircle(
        p,
        radius * 2.6,
        Paint()
          ..color = AppColors.alpha(AppColors.pureWhite, 0.14 + t * 0.16)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(
        p,
        radius,
        Paint()
          ..color = AppColors.alpha(AppColors.pureWhite, 0.55 + t * 0.42),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ProblemNodesPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.nodeCount != nodeCount;
}
