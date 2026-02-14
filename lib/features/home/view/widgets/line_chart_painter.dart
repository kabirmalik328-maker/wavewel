import 'dart:ui';
import 'package:flutter/material.dart';

class LineChartPainter extends CustomPainter {
  final List<double> data;

  LineChartPainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    final maxValue = data.reduce((a, b) => a > b ? a : b);
    final minValue = data.reduce((a, b) => a < b ? a : b);
    final range = maxValue - minValue;

    double getY(double value) {
      final normalized = range > 0 ? (value - minValue) / range : 0.5;
      return size.height -
          (normalized * size.height * 0.8) -
          (size.height * 0.1);
    }

    final path = Path();

    final dx = size.width / (data.length - 1);

    // Start point
    path.moveTo(0, getY(data[0]));

    // Smooth curve using quadraticBezierTo
    for (int i = 0; i < data.length - 1; i++) {
      final x1 = dx * i;
      final y1 = getY(data[i]);

      final x2 = dx * (i + 1);
      final y2 = getY(data[i + 1]);

      final midX = (x1 + x2) / 2;
      final midY = (y1 + y2) / 2;

      path.quadraticBezierTo(x1, y1, midX, midY);
    }

    // last point
    path.lineTo(size.width, getY(data.last));

    // Gradient paint (green → blue)
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF20C16C), // green
          Color(0xFF1B88E5), // blue
        ],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant LineChartPainter oldDelegate) => true;
}
