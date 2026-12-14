import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../../core/tokens.dart';

/// The one glass surface in the app.
///
/// It is built on [AdaptiveGlass], which uses the full shader on Impeller and a
/// calibrated lightweight shader on Skia and web, so the surface never silently
/// disappears on a device that cannot run the premium path. The tint is kept
/// fairly solid so body text stays comfortably above AA contrast; the glass
/// reads as glass through the blurred edge and the specular rim, not through
/// transparency over text.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.radius = Radii.lg,
    this.padding = const EdgeInsets.all(Space.x4),
    this.blur = 24,
    this.thickness = 16,
    this.tint,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double blur;
  final double thickness;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = tint ?? (dark ? const Color(0xFF241E19) : const Color(0xFFFFFDFA));
    return AdaptiveGlass(
      shape: LiquidRoundedSuperellipse(
        borderRadius: radius,
        side: BorderSide(
          color: dark
              ? Colors.white.withValues(alpha: 0.10)
              : Colors.white.withValues(alpha: 0.85),
          width: 1,
        ),
      ),
      settings: LiquidGlassSettings(
        blur: blur,
        thickness: thickness,
        glassColor: base.withValues(alpha: dark ? 0.50 : 0.42),
        lightIntensity: dark ? 0.30 : 0.55,
        lightAngle: 2.6,
        saturation: 1.15,
        refractiveIndex: 1.12,
        fresnelStrength: 0.7,
        shadowElevation: dark ? 0.4 : 1.0,
        shadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.35 : 0.10),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      quality: GlassQuality.standard,
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: dark ? 0.06 : 0.28),
                      Colors.white.withValues(alpha: 0),
                    ],
                    stops: const [0.0, 0.55],
                  ),
                ),
              ),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    ).withHairline(context, radius: radius);
  }
}

extension on Widget {
  /// A hairline inside the glass edge: the specular rim alone is subtle on a
  /// pale backdrop, and this keeps the panel's boundary legible.
  Widget withHairline(BuildContext context, {required double radius}) {
    final c = AppColors.of(context);
    return Stack(
      children: [
        this,
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: c.ink.withValues(alpha: 0.06),
                  width: 1,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The floating bottom bar: a glass pill that the page scrolls behind.
class GlassBar extends StatelessWidget {
  const GlassBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      radius: Radii.xl,
      blur: 22,
      thickness: 16,
      padding: const EdgeInsets.symmetric(
        horizontal: Space.x3,
        vertical: Space.x2,
      ),
      child: child,
    );
  }
}
