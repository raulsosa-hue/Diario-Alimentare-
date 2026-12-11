import 'package:flutter/material.dart';

/// Decorative outline used only for the thought fields.
class EntryThoughtIcon extends StatelessWidget {
  const EntryThoughtIcon({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 22,
    child: CustomPaint(painter: _BrainOutline(color)),
  );
}

class _BrainOutline extends CustomPainter {
  const _BrainOutline(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final ink = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final half = Path()
      ..moveTo(12, 5)
      ..cubicTo(12, 1.4, 6.6, 1, 6.2, 4.8)
      ..cubicTo(3.9, 5, 2.8, 7.3, 3.7, 9.2)
      ..cubicTo(1.7, 10.4, 1.4, 13.2, 3.4, 14.7)
      ..cubicTo(2.4, 16.8, 3.8, 19.2, 6.1, 19.4)
      ..cubicTo(6.7, 22.9, 12, 22.8, 12, 19.1);
    canvas.drawPath(half, ink);
    canvas.drawLine(const Offset(12, 5), const Offset(12, 19.1), ink);
    canvas.save();
    canvas.translate(24, 0);
    canvas.scale(-1, 1);
    canvas.drawPath(half, ink);
    canvas.restore();
    final folds = Path()
      ..moveTo(3.7, 9.2)
      ..quadraticBezierTo(4.9, 8.3, 6.8, 8.4)
      ..moveTo(6.1, 19.4)
      ..quadraticBezierTo(8, 19.7, 9, 18)
      ..moveTo(17.8, 4.8)
      ..quadraticBezierTo(18.9, 7.6, 16.5, 9.3)
      ..moveTo(20.6, 14.7)
      ..quadraticBezierTo(19.2, 15.6, 18.4, 14.1);
    canvas.drawPath(folds, ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BrainOutline oldDelegate) =>
      oldDelegate.color != color;
}
