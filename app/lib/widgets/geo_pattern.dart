import 'package:material_ui/material_ui.dart';

/// The faint diagonal and square line pattern used on the green hero areas.
class GeoPattern extends StatelessWidget {
  const GeoPattern({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _GeoPainter(), child: child);
}

class _GeoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final diagonal = Paint()
      ..color = const Color(0x12FFFFFF)
      ..strokeWidth = 1;
    final straight = Paint()
      ..color = const Color(0x09FFFFFF)
      ..strokeWidth = 1;
    final span = size.width + size.height;
    for (double d = -size.height; d < span; d += 24 * 1.4142) {
      canvas.drawLine(
        Offset(d, 0),
        Offset(d + size.height, size.height),
        diagonal,
      );
      canvas.drawLine(
        Offset(d, size.height),
        Offset(d + size.height, 0),
        diagonal,
      );
    }
    for (double x = 0; x < size.width; x += 34) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), straight);
    }
    for (double y = 0; y < size.height; y += 34) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), straight);
    }
  }

  @override
  bool shouldRepaint(_GeoPainter oldDelegate) => false;
}
