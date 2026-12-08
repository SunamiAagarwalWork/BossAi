import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// Thin vertical left-edge rail with glowing white sparkle markers
/// matching the reference visual language.
class LeftTimelineRail extends StatelessWidget {
  const LeftTimelineRail({
    super.key,
    required this.overallProgress,
    required this.layerProgress,
    required this.inThreeLayers,
  });

  /// Overall page scroll progress (0.0 .. 1.0).
  final double overallProgress;

  /// Pinned Three Layers progress (0.0 .. 1.0).
  final double layerProgress;

  /// Whether the user is currently inside the Three Layers section.
  final bool inThreeLayers;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox(
          width: 48,
          height: double.infinity,
          child: CustomPaint(
            painter: _LeftRailPainter(
              overallProgress: overallProgress,
              layerProgress: layerProgress,
              inThreeLayers: inThreeLayers,
            ),
          ),
        ),
      ),
    );
  }
}

class _LeftRailPainter extends CustomPainter {
  _LeftRailPainter({
    required this.overallProgress,
    required this.layerProgress,
    required this.inThreeLayers,
  });

  final double overallProgress;
  final double layerProgress;
  final bool inThreeLayers;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width * 0.6;
    final linePaint = Paint()
      ..color = const Color(0x2EFFFFFF)
      ..strokeWidth = 1.0;

    canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);

    // Highlight active progress segment along the rail
    final activeY = size.height *
        (inThreeLayers
            ? (0.28 + layerProgress * 0.44)
            : (0.12 + overallProgress * 0.76));

    final highlightShader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.transparent,
        Color(0xAAFFFFFF),
        Colors.transparent,
      ],
    ).createShader(
      Rect.fromLTWH(x - 1, activeY - 90, 2, 180),
    );

    canvas.drawLine(
      Offset(x, (activeY - 90).clamp(0.0, size.height)),
      Offset(x, (activeY + 90).clamp(0.0, size.height)),
      Paint()
        ..shader = highlightShader
        ..strokeWidth = 1.4,
    );

    // Static subtle sparkle nodes along the rail
    const anchors = [0.16, 0.34, 0.50, 0.68, 0.84];
    for (final a in anchors) {
      final y = size.height * a;
      final dist = (y - activeY).abs();
      final proximity = (1.0 - (dist / 120.0)).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(x, y),
        1.8 + proximity * 1.2,
        Paint()
          ..color = Color.lerp(
            const Color(0x44FFFFFF),
            AppColors.pureWhite,
            proximity,
          )!,
      );
    }

    // Active traveling sparkle orb
    canvas.drawCircle(
      Offset(x, activeY),
      10,
      Paint()
        ..color = const Color(0x38FFFFFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(
      Offset(x, activeY),
      4.5,
      Paint()
        ..color = const Color(0x666C63FF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(
      Offset(x, activeY),
      2.6,
      Paint()..color = AppColors.pureWhite,
    );
  }

  @override
  bool shouldRepaint(covariant _LeftRailPainter oldDelegate) =>
      oldDelegate.overallProgress != overallProgress ||
      oldDelegate.layerProgress != layerProgress ||
      oldDelegate.inThreeLayers != inThreeLayers;
}
