import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_content.dart';
import '../utils/math_utils.dart';

/// CustomPainter for the scroll-driven visual choreography inside the
/// pinned "Three Layers" stage:
/// - Layer 3a (0.00..0.38): Descending light beam, glowing central hub,
///   scattered pharma data nodes, and flowing white foundation curves.
/// - Layer 3b (0.32..0.72): Upward-traveling white vertical streaks + curved
///   semantic lines radiating behind the merging glass cards.
/// - Layer 3c (0.64..1.00): Rising vertical streaks feeding the dashboard &
///   voice assistant, plus ambient node sparkles.
class ThreeLayersBackdropPainter extends CustomPainter {
  ThreeLayersBackdropPainter({
    required this.progress,
    required this.ambientTick,
    required this.isMobile,
    required this.disableAnimations,
  });

  final double progress;
  final double ambientTick;
  final bool isMobile;
  final bool disableAnimations;

  @override
  void paint(Canvas canvas, Size size) {
    final p = disableAnimations ? 0.5 : progress;

    // Layer weights
    final w1 = MathUtils.bandWeight(p, 0.0, 0.06, 0.28, 0.40);
    final w2 = MathUtils.bandWeight(p, 0.28, 0.38, 0.62, 0.72);
    final w3 = MathUtils.bandWeight(p, 0.62, 0.72, 0.98, 1.05);

    // 1. Central radial soft white + indigo ambient pool
    final hubCenter = Offset(size.width * 0.52, size.height * 0.44);
    final poolShader = RadialGradient(
      colors: [
        AppColors.alpha(AppColors.pureWhite, 0.09),
        AppColors.alpha(AppColors.accent, 0.16),
        Colors.transparent,
      ],
      stops: const [0.0, 0.42, 1.0],
    ).createShader(
      Rect.fromCircle(center: hubCenter, radius: size.shortestSide * 0.52),
    );
    canvas.drawCircle(
      hubCenter,
      size.shortestSide * 0.52,
      Paint()..shader = poolShader,
    );

    // 2. Signature upward-traveling vertical white streaks driven by scroll `p`
    // As `p` increases (scrolling DOWN), streaks move UPWARD smoothly.
    if (!disableAnimations) {
      _paintUpwardStreaks(canvas, size, p);
    }

    // 3. Layer 1: Foundation hub, descending beam, scattered nodes & curved funnel
    if (w1 > 0.01) {
      _paintFoundationLayer(canvas, size, p, w1);
    }

    // 4. Layer 2: Central hub curved lines + vertical anchor beam
    if (w2 > 0.01) {
      _paintIntelligenceCurves(canvas, size, p, w2);
    }

    // 5. Layer 3: Rising connector streaks into dashboard & voice pill
    if (w3 > 0.01) {
      _paintApplicationConnectors(canvas, size, p, w3);
    }
  }

  void _paintUpwardStreaks(Canvas canvas, Size size, double p) {
    final count = isMobile ? 5 : 9;
    for (var i = 0; i < count; i++) {
      final rx = 0.12 + MathUtils.seededUnit(i * 11 + 5) * 0.78;
      final x = size.width * rx;
      final speed = 1.6 + MathUtils.seededUnit(i * 23 + 1) * 1.4;
      final len = (isMobile ? 65.0 : 105.0) +
          MathUtils.seededUnit(i * 37) * 85.0;

      final travelSpan = size.height + len * 2;
      final startPhase = MathUtils.seededUnit(i * 41) * travelSpan;
      // Increasing `p` reduces `y` -> streaks travel UP the screen
      var tipY = (startPhase - p * speed * travelSpan) % travelSpan;
      if (tipY < 0) tipY += travelSpan;
      tipY -= len * 0.5;

      final shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xCCFFFFFF),
          Color(0x44FFFFFF),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(x - 1, tipY, 2, len));

      canvas.drawLine(
        Offset(x, tipY),
        Offset(x, tipY + len),
        Paint()
          ..shader = shader
          ..strokeWidth = 1.3
          ..strokeCap = StrokeCap.round,
      );

      canvas.drawCircle(
        Offset(x, tipY),
        4.2,
        Paint()
          ..color = const Color(0x55FFFFFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawCircle(
        Offset(x, tipY),
        1.8,
        Paint()..color = AppColors.pureWhite,
      );
    }
  }

  void _paintFoundationLayer(
    Canvas canvas,
    Size size,
    double p,
    double weight,
  ) {
    final localT = MathUtils.remap(p, 0.0, 0.34);
    final hub = Offset(size.width * 0.52, size.height * 0.42);

    // Descending bright vertical beam entering the hub from top
    final beamBottom = MathUtils.lerpDouble(size.height * 0.10, hub.dy, localT);
    final beamRect = Rect.fromLTWH(hub.dx - 16, 0, 32, beamBottom);
    final beamGlow = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        Colors.transparent,
        AppColors.alpha(AppColors.pureWhite, 0.25 * weight),
        AppColors.alpha(AppColors.pureWhite, 0.85 * weight),
      ],
    ).createShader(beamRect);
    canvas.drawRect(
      Rect.fromLTWH(hub.dx - 10, 0, 20, beamBottom),
      Paint()
        ..shader = beamGlow
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );
    canvas.drawLine(
      Offset(hub.dx, 0),
      Offset(hub.dx, beamBottom),
      Paint()
        ..color = AppColors.alpha(AppColors.pureWhite, 0.9 * weight)
        ..strokeWidth = 2.0,
    );

    // Glowing horizontal BossAi foundation light bar near bottom + fan of curved lines
    final barY = size.height * 0.74;
    final barHalfW = size.width * (isMobile ? 0.34 : 0.28);
    final barShader = LinearGradient(
      colors: [
        Colors.transparent,
        AppColors.alpha(AppColors.pureWhite, 0.9 * weight),
        Colors.transparent,
      ],
    ).createShader(
      Rect.fromLTWH(hub.dx - barHalfW, barY - 2, barHalfW * 2, 4),
    );

    canvas.drawLine(
      Offset(hub.dx - barHalfW, barY),
      Offset(hub.dx + barHalfW, barY),
      Paint()
        ..shader = barShader
        ..strokeWidth = 2.6,
    );

    // Curved fan lines flowing down from the foundation bar
    final curveCount = isMobile ? 6 : 10;
    for (var i = 0; i < curveCount; i++) {
      final frac = i / (curveCount - 1) * 2 - 1; // -1 .. 1
      final startX = hub.dx + frac * barHalfW * 0.82;
      final endX = hub.dx + frac * barHalfW * 1.45;
      final path = Path()
        ..moveTo(startX, barY)
        ..cubicTo(
          startX,
          barY + size.height * 0.10,
          endX,
          barY + size.height * 0.14,
          endX,
          size.height * 0.96,
        );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.95
          ..color = AppColors.alpha(
            AppColors.pureWhite,
            (0.32 - frac.abs() * 0.14) * weight,
          ),
      );
    }

    // Central white glowing hub orb
    canvas.drawCircle(
      hub,
      36,
      Paint()
        ..color = AppColors.alpha(AppColors.pureWhite, 0.22 * weight)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawCircle(
      hub,
      17,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.alpha(AppColors.pureWhite, 0.98 * weight),
            AppColors.alpha(AppColors.accent, 0.65 * weight),
            AppColors.alpha(AppColors.pureWhite, 0.15 * weight),
          ],
        ).createShader(Rect.fromCircle(center: hub, radius: 17)),
    );

    // Scattered circular white data source nodes with angular circuit links
    final labels = AppContent.foundationNodeLabels;
    final nodeCount = isMobile ? 6 : labels.length;
    final converge = MathUtils.remap(p, 0.20, 0.36);

    for (var i = 0; i < nodeCount; i++) {
      final angle = -math.pi * 0.85 + (i / nodeCount) * math.pi * 1.75;
      final radiusX = size.width * (isMobile ? 0.30 : 0.27) *
          (0.75 + MathUtils.seededUnit(i * 9) * 0.35);
      final radiusY = size.height * 0.23 *
          (0.75 + MathUtils.seededUnit(i * 15) * 0.35);

      final spreadPos = Offset(
        hub.dx + math.cos(angle) * radiusX,
        hub.dy + math.sin(angle) * radiusY + 24,
      );
      final pos = MathUtils.lerpOffset(spreadPos, hub, converge * 0.65);

      // Angular stepped connector line to hub
      final mid = Offset(
        MathUtils.lerpDouble(pos.dx, hub.dx, 0.45),
        pos.dy,
      );
      final circuit = Path()
        ..moveTo(hub.dx, hub.dy)
        ..lineTo(mid.dx, mid.dy)
        ..lineTo(pos.dx, pos.dy);

      canvas.drawPath(
        circuit,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = AppColors.alpha(AppColors.pureWhite, 0.35 * weight),
      );

      // Circular white node badge
      final nodeR = isMobile ? 13.0 : 16.0;
      canvas.drawCircle(
        pos,
        nodeR + 4,
        Paint()
          ..color = AppColors.alpha(AppColors.pureWhite, 0.18 * weight)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.drawCircle(
        pos,
        nodeR,
        Paint()..color = AppColors.alpha(AppColors.pureWhite, 0.94 * weight),
      );
      canvas.drawCircle(
        pos,
        nodeR * 0.34,
        Paint()..color = AppColors.alpha(AppColors.accent, 0.85 * weight),
      );

      // Label next to node on desktop/tablet
      if (!isMobile && converge < 0.55) {
        final tp = TextPainter(
          text: TextSpan(
            text: labels[i],
            style: TextStyle(
              color: AppColors.alpha(
                AppColors.textPrimary,
                (1.0 - converge * 1.6).clamp(0.0, 1.0) * 0.85 * weight,
              ),
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy + nodeR + 6));
      }
    }
  }

  void _paintIntelligenceCurves(
    Canvas canvas,
    Size size,
    double p,
    double weight,
  ) {
    final center = Offset(size.width * 0.52, size.height * 0.54);

    // Bright vertical beam descending from the merged Knowledge Pill
    final beamBottom = size.height * 0.95;
    canvas.drawLine(
      Offset(center.dx, center.dy + 12),
      Offset(center.dx, beamBottom),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.alpha(AppColors.pureWhite, 0.95 * weight),
            AppColors.alpha(AppColors.accent, 0.45 * weight),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromLTWH(center.dx - 2, center.dy, 4, beamBottom - center.dy),
        )
        ..strokeWidth = 2.4,
    );

    canvas.drawLine(
      Offset(center.dx, center.dy + 12),
      Offset(center.dx, beamBottom),
      Paint()
        ..color = AppColors.alpha(AppColors.pureWhite, 0.32 * weight)
        ..strokeWidth = 14
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // Thin curved white lines flowing outward from the central hub
    final lineCount = isMobile ? 8 : 14;
    for (var i = 0; i < lineCount; i++) {
      final frac = i / (lineCount - 1) * 2 - 1;
      final spreadX = frac * size.width * 0.42;
      final path = Path()
        ..moveTo(center.dx, center.dy - 14)
        ..cubicTo(
          center.dx + spreadX * 0.2,
          center.dy - size.height * 0.16,
          center.dx + spreadX * 0.85,
          center.dy - size.height * 0.24,
          center.dx + spreadX,
          size.height * 0.14,
        );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = AppColors.alpha(
            AppColors.pureWhite,
            (0.28 - frac.abs() * 0.14) * weight,
          ),
      );
    }
  }

  void _paintApplicationConnectors(
    Canvas canvas,
    Size size,
    double p,
    double weight,
  ) {
    final centerX = size.width * 0.52;
    final bottomY = size.height * 0.96;
    final pillY = size.height * 0.78;

    for (var i = -2; i <= 2; i++) {
      final x = centerX + i * (isMobile ? 42.0 : 68.0);
      final shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          Colors.transparent,
          AppColors.alpha(AppColors.pureWhite, 0.65 * weight),
        ],
      ).createShader(Rect.fromLTWH(x - 1, pillY, 2, bottomY - pillY));

      canvas.drawLine(
        Offset(x, bottomY),
        Offset(x, pillY + 12),
        Paint()
          ..shader = shader
          ..strokeWidth = 1.2,
      );
      canvas.drawCircle(
        Offset(x, pillY + 12),
        2.0,
        Paint()..color = AppColors.alpha(AppColors.pureWhite, 0.9 * weight),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ThreeLayersBackdropPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.ambientTick != ambientTick ||
      oldDelegate.isMobile != isMobile ||
      oldDelegate.disableAnimations != disableAnimations;
}

/// Draws the animated white line chart + glowing crosshair inside the
/// Layer 3c dashboard mockup.
class DashboardLineChartPainter extends CustomPainter {
  DashboardLineChartPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = MathUtils.clamp01(progress);
    if (t <= 0.01) return;

    // Subtle baseline grid
    final gridPaint = Paint()
      ..color = const Color(0x16FFFFFF)
      ..strokeWidth = 0.8;
    for (var i = 1; i <= 3; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Smooth pharma trial velocity curve
    const points = [
      Offset(0.05, 0.76),
      Offset(0.24, 0.54),
      Offset(0.45, 0.62),
      Offset(0.66, 0.44),
      Offset(0.84, 0.22),
      Offset(0.95, 0.14),
    ];

    final path = Path()
      ..moveTo(points.first.dx * size.width, points.first.dy * size.height);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = Offset(points[i].dx * size.width, points[i].dy * size.height);
      final p1 = Offset(
          points[i + 1].dx * size.width, points[i + 1].dy * size.height);
      final cx = (p0.dx + p1.dx) / 2;
      path.cubicTo(cx, p0.dy, cx, p1.dy, p1.dx, p1.dy);
    }

    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    final extracted = metric.extractPath(0, metric.length * t);

    // White bloom + crisp core stroke
    canvas.drawPath(
      extracted,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.0
        ..color = const Color(0x38FFFFFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      extracted,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = AppColors.pureWhite,
    );

    // Active highlight crosshair at curve tip
    final tangent = metric.getTangentForOffset(metric.length * t);
    if (tangent != null) {
      final tip = tangent.position;
      canvas.drawLine(
        Offset(tip.dx, 0),
        Offset(tip.dx, size.height),
        Paint()
          ..color = const Color(0x33FFFFFF)
          ..strokeWidth = 0.8,
      );
      canvas.drawCircle(
        tip,
        7,
        Paint()
          ..color = const Color(0x55FFFFFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawCircle(tip, 2.8, Paint()..color = AppColors.pureWhite);
    }
  }

  @override
  bool shouldRepaint(covariant DashboardLineChartPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Draws the animated donut chart inside the Layer 3c dashboard mockup.
class DashboardDonutChartPainter extends CustomPainter {
  DashboardDonutChartPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = MathUtils.clamp01(progress);
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * 0.34;
    final stroke = radius * 0.36;

    // Track ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = const Color(0x18FFFFFF),
    );

    final rect = Rect.fromCircle(center: center, radius: radius);
    const segments = [
      (fraction: 0.44, color: AppColors.pureWhite),
      (fraction: 0.30, color: Color(0xAAFFFFFF)),
      (fraction: 0.26, color: AppColors.accent),
    ];

    var startAngle = -math.pi / 2;
    for (final seg in segments) {
      final sweep = math.pi * 2 * seg.fraction * t;
      if (sweep > 0.04) {
        canvas.drawArc(
          rect,
          startAngle,
          sweep - 0.08,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke
            ..strokeCap = StrokeCap.butt
            ..color = seg.color,
        );
      }
      startAngle += math.pi * 2 * seg.fraction;
    }
  }

  @override
  bool shouldRepaint(covariant DashboardDonutChartPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Draws the live white audio waveform inside the Layer 3c voice-assistant pill.
class VoiceWaveformPainter extends CustomPainter {
  VoiceWaveformPainter({
    required this.phase,
    required this.intensity,
    required this.disableAnimations,
  });

  final double phase;
  final double intensity;
  final bool disableAnimations;

  @override
  void paint(Canvas canvas, Size size) {
    final barCount = 34;
    final barSpacing = size.width / barCount;
    final midY = size.height / 2;
    final centerIndex = barCount / 2;

    for (var i = 0; i < barCount; i++) {
      // Leave clean breathing space under the central mic badge
      if ((i - centerIndex).abs() < 4.5) continue;

      final distFromEdge = math.min(i, barCount - 1 - i) / (barCount / 2);
      final envelope = (0.35 + distFromEdge * 0.65).clamp(0.2, 1.0);
      final wave = disableAnimations
          ? 0.45
          : (0.28 +
              0.72 *
                  (0.5 +
                      0.5 *
                          math.sin(phase * math.pi * 2 * 2.0 + i * 0.55) *
                          math.cos(phase * math.pi * 2 + i * 0.25)));
      final h = size.height * 0.72 * envelope * wave * intensity;
      final x = (i + 0.5) * barSpacing;

      canvas.drawLine(
        Offset(x, midY - h / 2),
        Offset(x, midY + h / 2),
        Paint()
          ..color = AppColors.alpha(AppColors.pureWhite, 0.78)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant VoiceWaveformPainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.intensity != intensity ||
      oldDelegate.disableAnimations != disableAnimations;
}
