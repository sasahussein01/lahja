import 'package:flutter/material.dart';

import '../../core/tokens.dart';

/// The backdrop the glass sits on. A glass surface can only refract what is
/// behind it, so the page carries a soft gradient and two wide, low-contrast
/// blobs in the accent and a cool counter-tone. Nothing here competes with the
/// text: both tones stay within a few percent of the base colour.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final c = AppColors.of(context);
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: dark
                    ? const [Color(0xFF1A1512), Color(0xFF0F0D0C)]
                    : const [Color(0xFFFDFAF5), Color(0xFFF0E7DB)],
              ),
            ),
          ),
        ),
        Positioned(
          top: -130,
          right: -90,
          child: _Blob(
            size: 340,
            color: c.primary.withValues(alpha: dark ? 0.38 : 0.30),
          ),
        ),
        Positioned(
          bottom: -160,
          left: -110,
          child: _Blob(
            size: 380,
            color: (dark ? const Color(0xFF2F5566) : const Color(0xFFC6D9DD))
                .withValues(alpha: dark ? 0.38 : 0.55),
          ),
        ),
        Positioned(
          top: 120,
          left: -140,
          child: _Blob(
            size: 300,
            color: (dark ? const Color(0xFF5A3A28) : const Color(0xFFF3D9C4))
                .withValues(alpha: dark ? 0.35 : 0.75),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: _SheenPainter(
                color: (dark ? Colors.white : const Color(0xFF8A6A4E))
                    .withValues(alpha: dark ? 0.035 : 0.03),
              ),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

/// Faint arcs behind everything. A blurred backdrop only reads as glass when
/// there is something to diffuse, and a smooth gradient alone is not enough.
class _SheenPainter extends CustomPainter {
  _SheenPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 46
      ..color = color;
    final center = Offset(size.width * 0.85, size.height * 0.18);
    for (var i = 1; i <= 3; i++) {
      canvas.drawCircle(center, size.width * (0.36 * i), paint);
    }
    final lower = Offset(size.width * 0.1, size.height * 0.82);
    for (var i = 1; i <= 2; i++) {
      canvas.drawCircle(lower, size.width * (0.30 * i), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SheenPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
            stops: const [0.0, 1.0],
          ),
        ),
      ),
    );
  }
}
