import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_content.dart';
import '../core/scroll/scroll_engine.dart';
import '../utils/math_utils.dart';
import '../utils/responsive.dart';
import '../widgets/glass_card.dart';

/// Section 5: Why BossAi — Faster, Fewer Errors, More Clarity.
/// Animated counters driven directly by scroll progress with clearly marked placeholders.
class WhyBossAiSection extends StatelessWidget {
  const WhyBossAiSection({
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
              final progress = scrollEngine.progressFor(SectionId.whyBossAi);
              final headerT = MathUtils.remap(progress, 0.0, 0.45);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Opacity(
                    opacity: headerT,
                    child: Transform.translate(
                      offset: Offset(0, (1 - headerT) * 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppContent.whyEyebrow,
                            style: theme.labelMedium?.copyWith(
                              color: AppColors.accent,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            AppContent.whyHeading,
                            style: theme.displayMedium?.copyWith(
                              fontSize: isMobile ? 32 : 44,
                            ),
                          ),
                          const SizedBox(height: 14),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 620),
                            child: Text(
                              AppContent.whyNote,
                              style: theme.bodyMedium?.copyWith(
                                color: AppColors.textMuted,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 44),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = isMobile ? 1 : 3;
                      final spacing = 22.0;
                      final cardW =
                          (constraints.maxWidth - spacing * (cols - 1)) / cols;

                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: List.generate(
                          AppContent.outcomeMetrics.length,
                          (i) {
                            final metric = AppContent.outcomeMetrics[i];
                            final countT = MathUtils.remap(
                              progress,
                              0.15 + i * 0.08,
                              0.85 + i * 0.05,
                            );
                            final currentValue = metric.targetValue * countT;
                            final formatted = metric.targetValue % 1 == 0
                                ? currentValue.round().toString()
                                : currentValue.toStringAsFixed(1);

                            return SizedBox(
                              width: cardW,
                              child: Opacity(
                                opacity: MathUtils.remap(progress, 0.08, 0.45),
                                child: GlassCard(
                                  hoverGlow: !isMobile,
                                  reduceBlur: isMobile,
                                  padding: EdgeInsets.all(isMobile ? 22 : 28),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          color: const Color(0x1A6C63FF),
                                          border: Border.all(
                                            color: AppColors.borderAccent,
                                          ),
                                        ),
                                        child: Text(
                                          metric.placeholderLabel,
                                          style: theme.labelMedium?.copyWith(
                                            fontSize: 10,
                                            letterSpacing: 1.0,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 22),
                                      Text(
                                        '${metric.prefix}$formatted${metric.suffix}',
                                        style: theme.displayLarge?.copyWith(
                                          fontSize: isMobile ? 46 : 56,
                                          color: AppColors.pureWhite,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        metric.title,
                                        style: theme.titleLarge?.copyWith(
                                          fontSize: 20,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        metric.description,
                                        style: theme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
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
