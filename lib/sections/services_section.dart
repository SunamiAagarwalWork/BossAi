import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_content.dart';
import '../core/scroll/scroll_engine.dart';
import '../utils/math_utils.dart';
import '../utils/responsive.dart';
import '../widgets/glass_card.dart';

/// Section 4: Services — AI tools, data engineering & cleaning,
/// analytics dashboards, and custom AI agents in glass cards with hover glow.
class ServicesSection extends StatelessWidget {
  const ServicesSection({
    super.key,
    required this.scrollEngine,
    required this.minHeight,
  });

  final ScrollEngine scrollEngine;
  final double minHeight;

  static const _icons = [
    Icons.auto_awesome_rounded,
    Icons.hub_outlined,
    Icons.insights_rounded,
    Icons.psychology_alt_outlined,
  ];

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
              final progress = scrollEngine.progressFor(SectionId.services);
              final headerOpacity = MathUtils.remap(progress, 0.0, 0.45);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Opacity(
                    opacity: headerOpacity,
                    child: Transform.translate(
                      offset: Offset(0, (1 - headerOpacity) * 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppContent.servicesEyebrow,
                            style: theme.labelMedium?.copyWith(
                              color: AppColors.accent,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            AppContent.servicesHeading,
                            style: theme.displayMedium?.copyWith(
                              fontSize: isMobile ? 32 : 44,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 560),
                            child: Text(
                              AppContent.servicesSubheading,
                              style: theme.bodyLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 44),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = isMobile ? 1 : 2;
                      final spacing = 22.0;
                      final cardWidth =
                          (constraints.maxWidth - spacing * (cols - 1)) / cols;

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children:
                            List.generate(AppContent.services.length, (i) {
                          final item = AppContent.services[i];
                          final cardT = MathUtils.remap(
                            progress,
                            0.10 + i * 0.10,
                            0.55 + i * 0.11,
                          );
                          return SizedBox(
                            width: cardWidth,
                            child: Opacity(
                              opacity: cardT,
                              child: Transform.translate(
                                offset: Offset(0, (1 - cardT) * 26),
                                child: GlassCard(
                                  hoverGlow: !isMobile,
                                  reduceBlur: isMobile,
                                  padding: EdgeInsets.all(isMobile ? 22 : 28),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            item.tag,
                                            style: theme.labelMedium?.copyWith(
                                              fontSize: 11,
                                              color: AppColors.textMuted,
                                              letterSpacing: 1.6,
                                            ),
                                          ),
                                          Container(
                                            width: 40,
                                            height: 40,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: const Color(0x18FFFFFF),
                                              border: Border.all(
                                                color: AppColors.borderSubtle,
                                              ),
                                            ),
                                            child: Icon(
                                              _icons[i],
                                              size: 19,
                                              color: AppColors.pureWhite,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 22),
                                      Text(
                                        item.title,
                                        style: theme.titleLarge?.copyWith(
                                          fontSize: 22,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        item.description,
                                        style: theme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
