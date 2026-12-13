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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final decoration = BoxDecoration(
      borderRadius: borderRadius,
      gradient: useGradient && gradientColors != null
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors!,
            )
          : null,
      color:
          (!useGradient) ? Colors.white.withValues(alpha: tintOpacity) : null,
      border: Border.all(
        color: cs.outlineVariant.withValues(alpha: isDark ? 0.18 : 0.28),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          blurRadius: 18,
          spreadRadius: 0,
          offset: const Offset(0, 10),
          color: Colors.black.withValues(alpha: isDark ? 0.22 : 0.08),
        ),
      ],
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
        child: enableBackdropFilter
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
                child: content,
              )
            : content,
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
