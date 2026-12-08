import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// Primary or secondary pill CTA button with soft white/indigo hover bloom.
class GlowButton extends StatefulWidget {
  const GlowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.primary = true,
    this.icon,
    this.compact = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool primary;
  final IconData? icon;
  final bool compact;

  @override
  State<GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<GlowButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final padding = widget.compact
        ? const EdgeInsets.symmetric(horizontal: 18, vertical: 10)
        : const EdgeInsets.symmetric(horizontal: 26, vertical: 15);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: widget.primary
                ? (_hovered ? AppColors.pureWhite : const Color(0xFFF0F2FF))
                : (_hovered
                    ? const Color(0x1EFFFFFF)
                    : const Color(0x0DFFFFFF)),
            border: Border.all(
              color: widget.primary
                  ? AppColors.pureWhite
                  : (_hovered
                      ? AppColors.borderActive
                      : AppColors.borderSubtle),
            ),
            boxShadow: widget.primary
                ? [
                    BoxShadow(
                      color: _hovered
                          ? const Color(0x55FFFFFF)
                          : const Color(0x30FFFFFF),
                      blurRadius: _hovered ? 28 : 18,
                      spreadRadius: _hovered ? 1 : -2,
                    ),
                    if (_hovered)
                      const BoxShadow(
                        color: Color(0x446C63FF),
                        blurRadius: 32,
                        spreadRadius: -2,
                      ),
                  ]
                : [
                    if (_hovered)
                      const BoxShadow(
                        color: Color(0x24FFFFFF),
                        blurRadius: 20,
                        spreadRadius: -4,
                      ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: widget.compact ? 13.5 : 14.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.15,
                      color: widget.primary
                          ? AppColors.background
                          : AppColors.textPrimary,
                    ),
              ),
              if (widget.icon != null) ...[
                const SizedBox(width: 8),
                Icon(
                  widget.icon,
                  size: widget.compact ? 15 : 16,
                  color: widget.primary
                      ? AppColors.background
                      : AppColors.textPrimary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
