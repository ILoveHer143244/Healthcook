import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// A box with a dashed rounded border (the upload area on the Scanner screen).
class DashedBorderBox extends StatelessWidget {
  const DashedBorderBox({super.key, required this.child, this.radius = 14, this.color});

  final Widget child;
  final double radius;
  final Color? color; // null: kFieldBorder

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _DashedPainter(radius, color ?? kFieldBorder), child: child);
  }
}

class _DashedPainter extends CustomPainter {
  _DashedPainter(this.radius, this.color);

  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 10) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedPainter old) => old.radius != radius || old.color != color;
}
