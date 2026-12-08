import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_content.dart';
import '../core/scroll/scroll_engine.dart';
import '../utils/responsive.dart';
import 'glow_button.dart';

/// Sticky top navigation bar.
/// Starts transparent at top and gains a frosted dark glass blur on scroll.
class StickyNavbar extends StatelessWidget {
  const StickyNavbar({
    super.key,
    required this.scrollEngine,
    required this.onSelectSection,
  });

  final ScrollEngine scrollEngine;
  final ValueChanged<SectionId> onSelectSection;

  @override
  Widget build(BuildContext context) {
    final device = Responsive.of(context);
    final isMobile = device == DeviceClass.mobile;
    final isTablet = device == DeviceClass.tablet;

    return AnimatedBuilder(
      animation: scrollEngine,
      builder: (context, _) {
        final elevated = scrollEngine.isNavbarElevated;
        return ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: elevated ? 16 : 0,
              sigmaY: elevated ? 16 : 0,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              height: 70,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 20 : (isTablet ? 36 : 72),
              ),
              decoration: BoxDecoration(
                color: elevated
                    ? const Color(0xBD05060F)
                    : Colors.transparent,
                border: Border(
                  bottom: BorderSide(
                    color: elevated
                        ? AppColors.borderSubtle
                        : Colors.transparent,
                  ),
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Responsive.maxContentWidth,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: _BrandLogo(
                          onTap: () => onSelectSection(SectionId.hero),
                        ),
                      ),
                      if (!isMobile)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ...AppContent.navItems.map(
                              (item) => _NavLink(
                                label: item.label,
                                onTap: () => onSelectSection(item.id),
                              ),
                            ),
                            const SizedBox(width: 12),
                            GlowButton(
                              label: AppContent.heroPrimaryCta,
                              compact: true,
                              onPressed: () =>
                                  onSelectSection(SectionId.contact),
                            ),
                          ],
                        )
                      else
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (MediaQuery.sizeOf(context).width >= 440) ...[
                              GlowButton(
                                label: AppContent.heroPrimaryCta,
                                compact: true,
                                onPressed: () =>
                                    onSelectSection(SectionId.contact),
                              ),
                              const SizedBox(width: 8),
                            ],
                            IconButton(
                              tooltip: 'Menu',
                              icon: const Icon(
                                Icons.menu_rounded,
                                color: AppColors.pureWhite,
                              ),
                              onPressed: () => _openMobileMenu(context),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _openMobileMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.backgroundElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: AppColors.borderSubtle),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppContent.brandName,
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                ...AppContent.navItems.map(
                  (item) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      item.label,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: AppColors.textMuted,
                    ),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      onSelectSection(item.id);
                    },
                  ),
                ),
                const SizedBox(height: 12),
                GlowButton(
                  label: AppContent.heroPrimaryCta,
                  icon: Icons.arrow_forward_rounded,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    onSelectSection(SectionId.contact);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BrandLogo extends StatelessWidget {
  const _BrandLogo({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0x18FFFFFF),
                border: Border.all(color: AppColors.borderActive),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x336C63FF),
                    blurRadius: 14,
                  ),
                ],
              ),
              child: Center(
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.pureWhite,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xCCFFFFFF),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              AppContent.brandName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    letterSpacing: -0.5,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 160),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: _hovered
                  ? AppColors.pureWhite
                  : AppColors.textSecondary,
            ),
            child: Text(widget.label),
          ),
        ),
      ),
    );
  }
}
