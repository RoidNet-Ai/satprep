import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Notebook paper background: faint ruled lines, a sunny margin line and
/// small hand-drawn stars. Programmatic only, no image assets.
class NotebookBackground extends StatelessWidget {
  const NotebookBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(painter: _PaperPainter(dark: dark)),
        ),
        child,
      ],
    );
  }
}

class _PaperPainter extends CustomPainter {
  _PaperPainter({required this.dark});
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = (dark ? AppColors.primaryDark : AppColors.violet)
          .withValues(alpha: dark ? 0.10 : 0.08)
      ..strokeWidth = 1.4;
    for (double y = 36; y < size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    final margin = Paint()
      ..color = AppColors.sunny.withValues(alpha: 0.55)
      ..strokeWidth = 3;
    canvas.drawLine(
        const Offset(26, 0), Offset(26, size.height), margin);
    // Doodle stars at fixed spots so the paper feels hand-decorated.
    final star = Paint()..color = AppColors.sunny.withValues(alpha: 0.8);
    final spots = <Offset>[
      Offset(size.width - 42, 54),
      Offset(size.width - 90, 150),
      const Offset(52, 210),
      Offset(size.width - 36, size.height - 120),
    ];
    for (final c in spots) {
      canvas.drawPath(_starPath(c, 9), star);
    }
  }

  Path _starPath(Offset c, double r) {
    final p = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = Offset(c.dx + radius * math.cos(a), c.dy + radius * math.sin(a));
      i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    return p..close();
  }

  @override
  bool shouldRepaint(_PaperPainter old) => old.dark != dark;
}

/// A sticker card: white paper, thick ink border, hard offset shadow and
/// playful asymmetric corners. The core surface of this app.
class StickerCard extends StatelessWidget {
  const StickerCard({
    super.key,
    required this.child,
    this.color,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.tilt = 0,
  });

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  /// Tiny rotation in radians for a stuck-on feel; keep text readable.
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.only(
      topLeft: const Radius.circular(20),
      topRight: const Radius.circular(8),
      bottomLeft: const Radius.circular(8),
      bottomRight: const Radius.circular(20),
    );
    final card = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? (dark ? AppColors.surfaceDark : Colors.white),
        borderRadius: radius,
        border: Border.all(
          color: dark ? AppColors.primaryDark : AppColors.ink,
          width: 2.2,
        ),
        boxShadow: [
          BoxShadow(
            color: dark ? Colors.black54 : AppColors.ink,
            offset: const Offset(4, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: child,
    );
    final tilted = tilt == 0 ? card : Transform.rotate(angle: tilt, child: card);
    if (onTap == null) return tilted;
    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: tilted,
    );
  }
}

/// Small sunny sticker label, slightly tilted.
class StickerChip extends StatelessWidget {
  const StickerChip({super.key, required this.text, this.icon, this.color});
  final String text;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.03,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color ?? AppColors.sunny,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: AppColors.ink, width: 1.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 15, color: AppColors.ink),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.ink,
                fontWeight: FontWeight.w900,
                fontSize: 13,
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Original graduation-cap + pencil drawing (no third-party logo, ever).
/// Used on onboarding, paywall and splash at different sizes.
class CapPencilArt extends StatelessWidget {
  const CapPencilArt({super.key, this.size = 150});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.82,
      child: CustomPaint(painter: _CapPencilPainter()),
    );
  }
}

class _CapPencilPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final ink = Paint()
      ..color = AppColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.022
      ..strokeJoin = StrokeJoin.round;

    // Sunny sun behind the cap.
    canvas.drawCircle(
      Offset(w * 0.78, h * 0.24),
      w * 0.15,
      Paint()..color = AppColors.sunny,
    );
    canvas.drawCircle(Offset(w * 0.78, h * 0.24), w * 0.15, ink);

    // Cap board (diamond).
    final board = Path()
      ..moveTo(w * 0.46, h * 0.10)
      ..lineTo(w * 0.92, h * 0.36)
      ..lineTo(w * 0.46, h * 0.62)
      ..lineTo(w * 0.02, h * 0.36)
      ..close();
    canvas.drawPath(board, Paint()..color = AppColors.violet);
    canvas.drawPath(board, ink);

    // Cap dome under the board.
    final dome = Path()
      ..moveTo(w * 0.24, h * 0.50)
      ..quadraticBezierTo(w * 0.46, h * 0.78, w * 0.68, h * 0.50)
      ..lineTo(w * 0.68, h * 0.40)
      ..quadraticBezierTo(w * 0.46, h * 0.60, w * 0.24, h * 0.40)
      ..close();
    canvas.drawPath(dome, Paint()..color = AppColors.violetDeep);
    canvas.drawPath(dome, ink);

    // Tassel.
    final tassel = Paint()
      ..color = AppColors.sunny
      ..strokeWidth = w * 0.035
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
        Offset(w * 0.88, h * 0.38), Offset(w * 0.88, h * 0.66), tassel);
    canvas.drawCircle(
        Offset(w * 0.88, h * 0.71), w * 0.045, Paint()..color = AppColors.sunny);
    canvas.drawCircle(Offset(w * 0.88, h * 0.71), w * 0.045, ink);
    canvas.drawCircle(Offset(w * 0.46, h * 0.36), w * 0.04,
        Paint()..color = AppColors.sunny);
    canvas.drawCircle(Offset(w * 0.46, h * 0.36), w * 0.04, ink);

    // Pencil leaning at the bottom.
    canvas.save();
    canvas.translate(w * 0.16, h * 0.86);
    canvas.rotate(-0.5);
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, -h * 0.045, w * 0.52, h * 0.09),
      Radius.circular(w * 0.02),
    );
    canvas.drawRRect(body, Paint()..color = AppColors.sunny);
    canvas.drawRRect(body, ink);
    final tip = Path()
      ..moveTo(w * 0.52, -h * 0.045)
      ..lineTo(w * 0.64, 0)
      ..lineTo(w * 0.52, h * 0.045)
      ..close();
    canvas.drawPath(tip, Paint()..color = Colors.white);
    canvas.drawPath(tip, ink);
    canvas.drawCircle(Offset(w * 0.615, 0), w * 0.018,
        Paint()..color = AppColors.ink);
    canvas.restore();

    // Stars.
    final starPaint = Paint()..color = AppColors.coral;
    for (final c in [Offset(w * 0.10, h * 0.16), Offset(w * 0.70, h * 0.86)]) {
      final p = Path();
      for (var i = 0; i < 10; i++) {
        final r = (i.isEven ? 0.05 : 0.023) * w;
        final a = -math.pi / 2 + i * math.pi / 5;
        final pt = Offset(c.dx + r * math.cos(a), c.dy + r * math.sin(a));
        i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
      }
      canvas.drawPath(p..close(), starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
