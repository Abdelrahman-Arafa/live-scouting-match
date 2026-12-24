import 'dart:math' as math;

import 'package:flutter/material.dart';

class PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.34)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2;
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      line,
    );
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.09,
      line,
    );
    final boxW = size.width * 0.56;
    final boxH = size.height * 0.16;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height),
        width: boxW,
        height: boxH,
      ),
      line,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(size.width / 2, 0),
        width: boxW,
        height: boxH,
      ),
      line,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ShotMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line =
        Paint()
          ..color = Colors.white.withValues(alpha: 0.42)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2;
    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.31,
        0,
        size.width * 0.38,
        size.height * 0.16,
      ),
      line,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.16),
        width: size.width * 0.34,
        height: size.height * 0.24,
      ),
      math.pi,
      math.pi,
      false,
      line,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
