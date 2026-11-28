import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// Simple charts for the admin pages, drawn by hand (no chart package needed).

const kChartGreen = Color(0xFF47D6A6);
const kChartLine = Color(0xFFDADADA);

/// One line on a [LineChart].
class ChartLine {
  final List<double> values;
  final Color color;
  final double width;

  const ChartLine(this.values, {this.color = kChartGreen, this.width = 2});
}

/// Line chart with a dashed grid, y-axis numbers on the left and labels under it.
class LineChart extends StatelessWidget {
  const LineChart({
    super.key,
    required this.lines,
    required this.labels,
    required this.maxY,
    this.steps = 4,
    this.height = 200,
    this.yFormat,
  });

  final List<ChartLine> lines;
  final List<String> labels;
  final double maxY;
  final int steps;
  final double height;
  final String Function(double)? yFormat;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _GridPainter(
          labels: labels,
          maxY: maxY,
          steps: steps,
          yFormat: yFormat,
          paintData: (canvas, plot) {
            for (final line in lines) {
              final paint = Paint()
                ..color = line.color
                ..strokeWidth = line.width
                ..style = PaintingStyle.stroke
                ..strokeJoin = StrokeJoin.round;
              final path = Path();
              for (int i = 0; i < line.values.length; i++) {
                final x = plot.left + plot.width * (line.values.length == 1 ? 0.5 : i / (line.values.length - 1));
                final y = plot.bottom - plot.height * (line.values[i] / maxY).clamp(0, 1);
                i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
              }
              canvas.drawPath(path, paint);
            }
          },
        ),
      ),
    );
  }
}

/// Bar chart with rounded green bars, a dashed grid and labels under each bar.
class BarChart extends StatelessWidget {
  const BarChart({
    super.key,
    required this.values,
    required this.labels,
    required this.maxY,
    this.steps = 4,
    this.height = 200,
    this.showYAxis = true,
    this.color = kChartGreen,
  });

  final List<double> values;
  final List<String> labels;
  final double maxY;
  final int steps;
  final double height;
  final bool showYAxis;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _GridPainter(
          labels: labels,
          maxY: maxY,
          steps: steps,
          showYAxis: showYAxis,
          centerLabels: true,
          paintData: (canvas, plot) {
            final slot = plot.width / values.length;
            final barWidth = math.min(slot * 0.6, 40.0);
            final paint = Paint()..color = color;
            for (int i = 0; i < values.length; i++) {
              final h = plot.height * (values[i] / maxY).clamp(0, 1);
              final left = plot.left + slot * i + (slot - barWidth) / 2;
              final rect = Rect.fromLTWH(left, plot.bottom - h, barWidth, h);
              canvas.drawRRect(
                RRect.fromRectAndCorners(rect,
                    topLeft: const Radius.circular(8), topRight: const Radius.circular(8)),
                paint,
              );
            }
          },
        ),
      ),
    );
  }
}

/// Ring chart with a legend under it ("Recipes  38%").
class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.parts, required this.colors, this.size = 150});

  final List<(String, double)> parts;
  final List<Color> colors;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(painter: _DonutPainter(parts.map((p) => p.$2).toList(), colors)),
        ),
        const SizedBox(height: 16),
        for (int i = 0; i < parts.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                CircleAvatar(radius: 4, backgroundColor: colors[i % colors.length]),
                const SizedBox(width: 8),
                Expanded(child: Text(parts[i].$1, style: const TextStyle(fontSize: 11, color: kTextGrey))),
                Text('${parts[i].$2.round()}%', style: const TextStyle(fontSize: 11, color: kTextGrey)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Small colored dots with names under a chart ("● Day 1  ● Day 7").
class ChartLegend extends StatelessWidget {
  const ChartLegend({super.key, required this.items});
  final List<(String, Color)> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      children: [
        for (final (name, color) in items)
          Row(mainAxisSize: MainAxisSize.min, children: [
            CircleAvatar(radius: 4, backgroundColor: color),
            const SizedBox(width: 4),
            Text(name, style: const TextStyle(fontSize: 10, color: kTextGrey)),
          ]),
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter({
    required this.labels,
    required this.maxY,
    required this.steps,
    required this.paintData,
    this.showYAxis = true,
    this.centerLabels = false,
    this.yFormat,
  });

  final List<String> labels;
  final double maxY;
  final int steps;
  final bool showYAxis;
  final bool centerLabels;
  final String Function(double)? yFormat;
  final void Function(Canvas canvas, Rect plot) paintData;

  static const _labelStyle = TextStyle(fontSize: 10, color: kTextGrey);

  TextPainter _text(String s) => TextPainter(text: TextSpan(text: s, style: _labelStyle), textDirection: TextDirection.ltr)
    ..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final leftPad = showYAxis ? 40.0 : 4.0;
    final plot = Rect.fromLTRB(leftPad, 8, size.width - 8, size.height - 22);
    final grid = Paint()
      ..color = kChartLine
      ..strokeWidth = 1;

    // Horizontal lines + y numbers.
    for (int i = 0; i <= steps; i++) {
      final y = plot.bottom - plot.height * i / steps;
      _dashed(canvas, Offset(plot.left, y), Offset(plot.right, y), grid);
      if (showYAxis) {
        final value = maxY * i / steps;
        final tp = _text(yFormat?.call(value) ?? value.round().toString());
        tp.paint(canvas, Offset(plot.left - tp.width - 8, y - tp.height / 2));
      }
    }

    // Vertical lines + labels.
    final n = labels.length;
    for (int i = 0; i < n; i++) {
      final x = centerLabels
          ? plot.left + plot.width * (i + 0.5) / n
          : plot.left + plot.width * (n == 1 ? 0.5 : i / (n - 1));
      _dashed(canvas, Offset(x, plot.top), Offset(x, plot.bottom), grid);
      final tp = _text(labels[i]);
      final dx = (x - tp.width / 2).clamp(0.0, size.width - tp.width);
      tp.paint(canvas, Offset(dx, plot.bottom + 6));
    }

    paintData(canvas, plot);
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dash = 4.0, gap = 4.0;
    final total = (b - a).distance;
    final dir = (b - a) / total;
    for (double d = 0; d < total; d += dash + gap) {
      canvas.drawLine(a + dir * d, a + dir * math.min(d + dash, total), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.values, this.colors);
  final List<double> values;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final total = values.fold<double>(0, (a, b) => a + b);
    double start = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      final sweep = 2 * math.pi * values[i] / total;
      canvas.drawArc(
        rect,
        start,
        sweep,
        false,
        Paint()
          ..color = colors[i % colors.length]
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
