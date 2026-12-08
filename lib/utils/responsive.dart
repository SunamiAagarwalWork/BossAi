import 'package:flutter/widgets.dart';

/// Responsive breakpoints matching spec:
/// mobile < 600, tablet < 1024, desktop >= 1024.
enum DeviceClass { mobile, tablet, desktop }

abstract final class Responsive {
  static const double mobileMax = 600;
  static const double tabletMax = 1024;
  static const double maxContentWidth = 1240;

  static DeviceClass of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return fromWidth(width);
  }

  static DeviceClass fromWidth(double width) {
    if (width < mobileMax) return DeviceClass.mobile;
    if (width < tabletMax) return DeviceClass.tablet;
    return DeviceClass.desktop;
  }

  static bool isMobile(BuildContext context) =>
      of(context) == DeviceClass.mobile;

  static bool isDesktop(BuildContext context) =>
      of(context) == DeviceClass.desktop;

  static EdgeInsets sectionPadding(BuildContext context) {
    final device = of(context);
    switch (device) {
      case DeviceClass.mobile:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 64);
      case DeviceClass.tablet:
        return const EdgeInsets.symmetric(horizontal: 40, vertical: 80);
      case DeviceClass.desktop:
        return const EdgeInsets.symmetric(horizontal: 72, vertical: 96);
    }
  }

  /// Caps particle density so mid-range laptops and mobile stay smooth at 60fps.
  static int heroParticleCount(DeviceClass device) {
    switch (device) {
      case DeviceClass.mobile:
        return 22;
      case DeviceClass.tablet:
        return 38;
      case DeviceClass.desktop:
        return 56;
    }
  }
}
