import 'dart:math' as math;
import 'dart:ui';

/// Pure math helpers for scroll-driven interpolation and deterministic particle placement.
abstract final class MathUtils {
  /// Clamps [value] to [0.0, 1.0].
  static double clamp01(double value) => value.clamp(0.0, 1.0).toDouble();

  /// Smooth Hermite interpolation over [0.0, 1.0].
  static double smoothstep(double t) {
    final x = clamp01(t);
    return x * x * (3.0 - 2.0 * x);
  }

  /// Maps [value] from [min, max] into [0.0, 1.0] with optional smoothstep.
  static double remap(
    double value,
    double min,
    double max, {
    bool smooth = true,
  }) {
    if ((max - min).abs() < 1e-6) return 0.0;
    final raw = clamp01((value - min) / (max - min));
    return smooth ? smoothstep(raw) : raw;
  }

  /// Bell-shaped visibility curve peaking at 1.0 between [inEnd, outStart].
  static double bandWeight(
    double progress,
    double inStart,
    double inEnd,
    double outStart,
    double outEnd,
  ) {
    if (progress <= inStart || progress >= outEnd) return 0.0;
    if (progress < inEnd) return remap(progress, inStart, inEnd);
    if (progress > outStart) return 1.0 - remap(progress, outStart, outEnd);
    return 1.0;
  }

  static double lerpDouble(double a, double b, double t) => a + (b - a) * t;

  static Offset lerpOffset(Offset a, Offset b, double t) =>
      Offset(lerpDouble(a.dx, b.dx, t), lerpDouble(a.dy, b.dy, t));

  /// Deterministic pseudo-random generator seeded by integer index.
  static double seededUnit(int seed) {
    final x = math.sin(seed * 12.9898 + 78.233) * 43758.5453;
    return x - x.floorToDouble();
  }
}
