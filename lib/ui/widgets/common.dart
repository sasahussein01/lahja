import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/tokens.dart';

/// The app's mark: two speech arcs inside a clay tile. Painted, not imported,
/// so it stays crisp at every size and carries no licence.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.primary,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: CustomPaint(painter: _MarkPainter(color: c.primaryInk)),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = size.width * 0.085;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.24;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -0.75,
      1.5,
      false,
      paint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.52),
      -0.75,
      1.5,
      false,
      paint,
    );
    final dot = Paint()..color = color;
    canvas.drawCircle(
      center.translate(0, size.height * 0.3),
      size.width * 0.045,
      dot,
    );
  }

  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// A flat card: the only container shape in the app.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Space.x4),
    this.color,
    this.border = true,
    this.radius = Radii.lg,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final bool border;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: c.line) : null,
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: content,
      ),
    );
  }
}

/// The main action button. Shows a spinner in place of the icon while working,
/// and keeps its size so the layout never jumps.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final enabled = onPressed != null && !loading;
    final child = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: Space.x5),
      decoration: BoxDecoration(
        color: enabled ? c.primary : c.primary.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (loading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: c.primaryInk,
              ),
            )
          else if (icon != null)
            Icon(icon, size: 19, color: c.primaryInk),
          if (loading || icon != null) const SizedBox(width: Space.x2),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'PlexArabic',
                fontSize: 15.5,
                fontWeight: FontWeight.w600,
                color: c.primaryInk,
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.md),
          onTap: enabled ? onPressed : null,
          child: expand ? SizedBox(width: double.infinity, child: child) : child,
        ),
      ),
    );
  }
}

/// Secondary button: quiet, outlined, same height as the primary one.
class QuietButton extends StatelessWidget {
  const QuietButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.expand = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.md),
        onTap: onPressed,
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: Space.x4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(color: c.line),
            color: c.surface,
          ),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: c.inkSoft),
                const SizedBox(width: Space.x2),
              ],
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'PlexArabic',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: c.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A square icon button with a soft surface, used for row-level actions.
class IconSquare extends StatelessWidget {
  const IconSquare({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.size = 42,
    this.iconSize = 19,
    this.color,
    this.background,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final double size;
  final double iconSize;
  final Color? color;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.sm),
        onTap: onTap,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: background ?? c.surfaceAlt,
            borderRadius: BorderRadius.circular(Radii.sm),
          ),
          child: Icon(icon, size: iconSize, color: color ?? c.inkSoft),
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// A compact switch. The Material one is heavy next to this type scale.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    this.onChanged,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          width: 44,
          height: 26,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? c.primary : c.surfaceSunken,
            borderRadius: BorderRadius.circular(Radii.pill),
            border: Border.all(color: value ? c.primary : c.line),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            alignment: value
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: value ? c.primaryInk : c.surface,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A small label chip.
class Tag extends StatelessWidget {
  const Tag({
    super.key,
    required this.label,
    this.color,
    this.background,
    this.icon,
  });

  final String label;
  final Color? color;
  final Color? background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.x2 + 2, vertical: 5),
      decoration: BoxDecoration(
        color: background ?? c.primarySoft,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color ?? c.primary),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: 'PlexArabic',
              fontSize: 11.5,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: color ?? c.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Section heading used on the settings and history screens.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.x2, right: Space.x1),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'PlexArabic',
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
          color: c.inkFaint,
        ),
      ),
    );
  }
}

/// Animated two-or-more way switch. One pill slides between the options, so the
/// eye follows the choice instead of re-reading the row.
class Segmented<T> extends StatelessWidget {
  const Segmented({
    super.key,
    required this.values,
    required this.labelOf,
    required this.selected,
    required this.onChanged,
    this.height = 46,
    this.onGlass = false,
  });

  final List<T> values;
  final String Function(T) labelOf;
  final T selected;
  final ValueChanged<T> onChanged;
  final double height;
  final bool onGlass;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final index = values.indexOf(selected);
    // On glass in the dark theme the track and the pill were nearly the same
    // value, so the selected state read by text weight alone. The pill is now
    // lifted a step and carries an accent hairline.
    final pillColor = onGlass
        ? (dark
            ? Color.lerp(c.surface, Colors.white, 0.13)!
            : c.surface.withValues(alpha: 0.92))
        : c.surface;
    final pillBorder = onGlass
        ? (dark ? c.primary.withValues(alpha: 0.45) : c.surface.withValues(alpha: 0.9))
        : c.line;
    return Container(
      height: height,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: onGlass
            ? (dark ? c.ink.withValues(alpha: 0.10) : c.ink.withValues(alpha: 0.05))
            : c.surfaceAlt,
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / values.length;
          return Stack(
            children: [
              // Directional, not left: in an RTL layout the first option sits on
              // the right, and a physical `left` would highlight the wrong one.
              AnimatedPositionedDirectional(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                start: itemWidth * index,
                top: 0,
                bottom: 0,
                width: itemWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: pillColor,
                    borderRadius: BorderRadius.circular(Radii.sm - 3),
                    border: Border.all(color: pillBorder),
                    boxShadow: onGlass
                        ? [
                            BoxShadow(
                              color: c.ink.withValues(alpha: 0.06),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
              Row(
                children: [
                  for (final value in values)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onChanged(value),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 180),
                            style: TextStyle(
                              fontFamily: 'PlexArabic',
                              fontSize: 14,
                              fontWeight: value == selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: value == selected ? c.ink : c.inkSoft,
                            ),
                            child: Text(labelOf(value)),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A calm illustration for empty states: three offset arcs and a dot, painted
/// from the palette so it follows the theme.
class EmptyArt extends StatelessWidget {
  const EmptyArt({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ArtPainter(color: c.primary, line: c.line)),
    );
  }
}

class _ArtPainter extends CustomPainter {
  _ArtPainter({required this.color, required this.line});

  final Color color;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final center = Offset(w / 2, size.height / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.028
      ..strokeCap = StrokeCap.round;

    base.color = line.withValues(alpha: 0.9);
    canvas.drawCircle(center, w * 0.4, base);

    base.color = color.withValues(alpha: 0.35);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: w * 0.29),
      2.1,
      2.4,
      false,
      base,
    );
    base.color = color;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: w * 0.17),
      2.1,
      2.4,
      false,
      base,
    );
    canvas.drawCircle(
      center.translate(-w * 0.02, w * 0.13),
      w * 0.032,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _ArtPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.line != line;
}

void showToast(BuildContext context, String message, {bool error = false}) {
  final c = AppColors.of(context);
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 2),
      backgroundColor: error ? c.danger : c.ink,
      content: Row(
        children: [
          Icon(
            error ? LucideIcons.circleAlert : LucideIcons.check,
            size: 17,
            color: error ? Colors.white : c.bg,
          ),
          const SizedBox(width: Space.x2),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: 'PlexArabic',
                fontSize: 14,
                height: 1.5,
                color: error ? Colors.white : c.bg,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
