import 'package:flutter/material.dart';

class MiniGraphPainter extends CustomPainter {
  final List<double> data;
  final Color color;
  final double progress;

  const MiniGraphPainter({
    required this.data,
    required this.color,
    this.progress = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    final step = size.width / (data.length - 1);

    // ── Fill ──────────────────────────────────────────────────────────────
    final fill = Path()..moveTo(0, size.height);
    for (int i = 0; i < data.length; i++) {
      final x = i * step;
      final y = size.height - data[i] * size.height * progress;
      if (i == 0) {
        fill.lineTo(x, y);
      } else {
        final px = (i - 1) * step;
        final py = size.height - data[i - 1] * size.height * progress;
        final cx = (px + x) / 2;
        fill.cubicTo(cx, py, cx, y, x, y);
      }
    }
    fill.lineTo(size.width, size.height);
    fill.close();

    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.28),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(Offset.zero & size),
    );

    // ── Line ──────────────────────────────────────────────────────────────
    final line = Path();
    for (int i = 0; i < data.length; i++) {
      final x = i * step;
      final y = size.height - data[i] * size.height * progress;
      if (i == 0) {
        line.moveTo(x, y);
      } else {
        final px = (i - 1) * step;
        final py = size.height - data[i - 1] * size.height * progress;
        final cx = (px + x) / 2;
        line.cubicTo(cx, py, cx, y, x, y);
      }
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = color.withValues(alpha: 0.85)
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // ── Terminal dot ──────────────────────────────────────────────────────
    if (progress > 0.75) {
      final dotOpacity = ((progress - 0.75) / 0.25).clamp(0.0, 1.0);
      final lx = (data.length - 1) * step;
      final ly = size.height - data.last * size.height * progress;
      canvas.drawCircle(
        Offset(lx, ly),
        2.8,
        Paint()..color = color.withValues(alpha: dotOpacity),
      );
      // Outer ring
      canvas.drawCircle(
        Offset(lx, ly),
        5.0,
        Paint()
          ..color = color.withValues(alpha: dotOpacity * 0.25)
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(MiniGraphPainter old) =>
      old.progress != progress || old.color != color;
}
