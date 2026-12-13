import 'dart:ui';
import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final List<Color>? gradientColors;
  final double blurSigma;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  /// Se false, o card fica só “frost”: uma película translúcida (sem gradiente interno)
  final bool useGradient;

  /// Opacidade do “vidro” quando useGradient=false
  final double tintOpacity;

  /// Permite manter o visual glass sem calcular blur ao vivo.
  /// Útil em telas com muitos cards simultâneos, como a home.
  final bool enableBackdropFilter;

  const GlassCard({
    super.key,
    required this.child,
    this.gradientColors,
    this.borderRadius = const BorderRadius.all(Radius.circular(22)),
    this.blurSigma = 14,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
    this.useGradient = true,
    this.tintOpacity = 0.10,
    this.enableBackdropFilter = true,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final decoration = BoxDecoration(
      borderRadius: borderRadius,
      color: cs.surfaceContainerHighest,
      border: Border.all(color: cs.outlineVariant),
    );

    final content = DecoratedBox(
      decoration: decoration,
      child: Padding(
        padding: padding,
        child: child,
      ),
    );

    final card = RepaintBoundary(
      child: ClipRRect(
        borderRadius: borderRadius,
        child: content,
      ),
    );

    if (onTap == null) return card;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTap,
        child: card,
      ),
    );
  }
}
