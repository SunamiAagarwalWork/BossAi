import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_content.dart';
import '../core/scroll/scroll_engine.dart';
import '../painters/problem_nodes_painter.dart';
import '../utils/math_utils.dart';
import '../utils/responsive.dart';
import '../widgets/glass_card.dart';

/// Section 2: The Problem — Slow, Expensive, Messy Data.
/// Visualizes scattered messy nodes gradually organizing as the user scrolls.
class ProblemSection extends StatelessWidget {
  const ProblemSection({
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
              final entry = scrollEngine.progressFor(SectionId.problem);
              final organize =
                  scrollEngine.transitProgressFor(SectionId.problem);

              final copyColumn = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppContent.problemEyebrow,
                    style: theme.labelMedium?.copyWith(
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    AppContent.problemHeading,
                    style: theme.displayMedium?.copyWith(
                      fontSize: isMobile ? 32 : 44,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    AppContent.problemBody,
                    style: theme.bodyLarge,
                  ),
                  const SizedBox(height: 32),
                  ...List.generate(AppContent.problemPoints.length, (index) {
                    final point = AppContent.problemPoints[index];
                    final itemProgress = MathUtils.remap(
                      entry,
                      index * 0.14,
                      0.45 + index * 0.18,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Opacity(
                        opacity: itemProgress,
                        child: Transform.translate(
                          offset: Offset(0, (1.0 - itemProgress) * 18),
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                            borderRadius: 16,
                            reduceBlur: isMobile,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  point.code,
                                  style: theme.labelMedium?.copyWith(
                                    color: AppColors.pureWhite,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        point.title,
                                        style: theme.titleLarge?.copyWith(
                                          fontSize: 17,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        point.subtitle,
                                        style: theme.bodyMedium?.copyWith(
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              );

              final diagram = RepaintBoundary(
                child: GlassCard(
                  padding: const EdgeInsets.all(20),
                  borderRadius: 24,
                  reduceBlur: isMobile,
                  height: isMobile ? 280 : 440,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: ProblemNodesPainter(
                            progress: organize,
                            nodeCount: isMobile ? 16 : 24,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        bottom: 14,
                        child: Text(
                          organize < 0.5
                              ? 'UNSTRUCTURED SILOS'
                              : 'STRUCTURED SCHEMA',
                          style: theme.labelMedium?.copyWith(
                            fontSize: 10.5,
                            letterSpacing: 1.8,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 16,
                        bottom: 14,
                        child: Text(
                          '${(organize * 100).round()}% ALIGNED',
                          style: theme.labelMedium?.copyWith(
                            fontSize: 10.5,
                            letterSpacing: 1.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );

              if (isMobile) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    copyColumn,
                    const SizedBox(height: 28),
                    diagram,
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 5, child: copyColumn),
                  const SizedBox(width: 56),
                  Expanded(flex: 6, child: diagram),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
