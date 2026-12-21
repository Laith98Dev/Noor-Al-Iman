import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../core/theme/app_theme.dart';

/// The Noor Al-Iman mark, drawn from the design SVG (64 x 64 viewBox).
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 64,
    this.showName = false,
    this.onHero = true,
  });

  final double size;
  final bool showName;
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scheme = Theme.of(context).colorScheme;
    final book = onHero ? const Color(0xFFF7F5EF) : scheme.primary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size.square(size),
          painter: _LogoPainter(
            star: tokens.gold,
            hole: onHero ? tokens.hero : scheme.surface,
            book: book,
          ),
        ),
        if (showName) ...[
          const SizedBox(height: 10),
          Text(
            AppStrings.appName,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: onHero ? tokens.onHero : scheme.onSurface,
            ),
          ),
        ],
      ],
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter({required this.star, required this.hole, required this.book});

  final Color star;
  final Color hole;
  final Color book;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    final starPaint = Paint()..color = star;
    final square = RRect.fromRectAndRadius(
      const Rect.fromLTWH(25, 5, 14, 14),
      const Radius.circular(1.5),
    );
    canvas.drawRRect(square, starPaint);
    canvas.save();
    canvas.translate(32, 12);
    canvas.rotate(math.pi / 4);
    canvas.translate(-32, -12);
    canvas.drawRRect(square, starPaint);
    canvas.restore();
    canvas.drawCircle(const Offset(32, 12), 3, Paint()..color = hole);

    final left = Path()
      ..moveTo(30, 57)
      ..cubicTo(24, 52.5, 15, 51, 6, 52)
      ..lineTo(6, 28)
      ..cubicTo(15, 27, 24, 28.5, 30, 33)
      ..close();
    final right = Path()
      ..moveTo(34, 57)
      ..cubicTo(40, 52.5, 49, 51, 58, 52)
      ..lineTo(58, 28)
      ..cubicTo(49, 27, 40, 28.5, 34, 33)
      ..close();
    canvas.drawPath(left, Paint()..color = book);
    canvas.drawPath(right, Paint()..color = book.withValues(alpha: 0.82));
  }

  @override
  bool shouldRepaint(_LogoPainter old) =>
      old.star != star || old.hole != hole || old.book != book;
}
