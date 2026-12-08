import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

/// Frosted glassmorphism container using [ClipRRect] and [BackdropFilter].
/// Supports optional pointer hover glow on desktop/web.
class GlassCard extends StatefulWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.borderRadius = 20,
    this.blurSigma = 14,
    this.fillColor = AppColors.surfaceGlass,
    this.borderColor = AppColors.borderSubtle,
    this.hoverGlow = false,
    this.reduceBlur = false,
    this.width,
    this.height,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blurSigma;
  final Color fillColor;
  final Color borderColor;
  final bool hoverGlow;
  final bool reduceBlur;
  final double? width;
  final double? height;

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final activeGlow = widget.hoverGlow && _hovered;
    final effectiveSigma = widget.reduceBlur ? 0.0 : widget.blurSigma;

    final cardContent = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      width: widget.width,
      height: widget.height,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: activeGlow ? AppColors.surfaceGlassStrong : widget.fillColor,
        borderRadius: BorderRadius.circular(widget.borderRadius),
        border: Border.all(
          color: activeGlow ? AppColors.borderActive : widget.borderColor,
          width: 1.0,
        ),
        gradient: activeGlow
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0x22FFFFFF),
                  Color(0x126C63FF),
                  Color(0x0CFFFFFF),
                ],
              )
            : const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0x16FFFFFF),
                  Color(0x08FFFFFF),
                ],
              ),
        boxShadow: activeGlow
            ? [
                const BoxShadow(
                  color: Color(0x28FFFFFF),
                  blurRadius: 28,
                  spreadRadius: -6,
                ),
                const BoxShadow(
                  color: Color(0x336C63FF),
                  blurRadius: 36,
                  spreadRadius: -8,
                ),
              ]
            : const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 24,
                  offset: Offset(0, 12),
                ),
              ],
      ),
      child: widget.child,
    );

    final clipped = ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: effectiveSigma > 0
          ? BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: effectiveSigma,
                sigmaY: effectiveSigma,
              ),
              child: cardContent,
            )
          : cardContent,
    );

    if (!widget.hoverGlow) return clipped;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? 1.015 : 1.0,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: clipped,
      ),
    );
  }
}
