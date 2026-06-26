import 'dart:math' as math;
import 'package:flutter/material.dart';

// ─── Data classes ─────────────────────────────────────────────────────────────

class Particle {
  final double x, y, radius, opacity, speed, drift, phase;
  final Color color;
  const Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.opacity,
    required this.speed,
    required this.drift,
    required this.phase,
    required this.color,
  });
}

class Star {
  final double x, y, radius, baseOpacity, twinkleSpeed, phase;
  const Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.baseOpacity,
    required this.twinkleSpeed,
    required this.phase,
  });
}

List<Particle> generateParticles(math.Random rng, int count) {
  const colors = [
    Color(0xFF7C6CFF),
    Color(0xFF66D9FF),
    Color(0xFF38D39F),
    Colors.white,
  ];
  return List.generate(count, (_) => Particle(
    x: rng.nextDouble(),
    y: rng.nextDouble(),
    radius: rng.nextDouble() * 1.4 + 0.4,
    opacity: rng.nextDouble() * 0.07 + 0.02,
    speed: rng.nextDouble() * 0.4 + 0.1,
    drift: rng.nextDouble() * 2.0 + 0.5,
    phase: rng.nextDouble() * math.pi * 2,
    color: colors[rng.nextInt(colors.length)],
  ));
}

List<Star> generateStars(math.Random rng, int count) {
  return List.generate(count, (_) => Star(
    x: rng.nextDouble(),
    y: rng.nextDouble(),
    radius: rng.nextDouble() * 0.8 + 0.2,
    baseOpacity: rng.nextDouble() * 0.14 + 0.04,
    twinkleSpeed: rng.nextDouble() * 1.4 + 0.3,
    phase: rng.nextDouble() * math.pi * 2,
  ));
}

// ─── Painter ──────────────────────────────────────────────────────────────────

class BackgroundPainter extends CustomPainter {
  final double time;
  final List<Particle> particles;
  final List<Star> stars;

  const BackgroundPainter({
    required this.time,
    required this.particles,
    required this.stars,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawBase(canvas, size);
    _drawGlows(canvas, size);
    _drawStars(canvas, size);
    _drawParticles(canvas, size);
  }

  void _drawBase(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0F1115), Color(0xFF090C11)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, paint);
  }

  void _drawGlows(Canvas canvas, Size size) {
    _radialGlow(
      canvas,
      Offset(
        size.width * 0.28 + math.sin(time * 0.28) * 55,
        size.height * 0.22 + math.cos(time * 0.18) * 40,
      ),
      300,
      const Color(0xFF7C6CFF),
      0.07,
    );
    _radialGlow(
      canvas,
      Offset(
        size.width * 0.76 + math.cos(time * 0.22) * 50,
        size.height * 0.62 + math.sin(time * 0.32) * 55,
      ),
      260,
      const Color(0xFF66D9FF),
      0.045,
    );
    _radialGlow(
      canvas,
      Offset(
        size.width * 0.50 + math.sin(time * 0.14) * 70,
        size.height * 0.82 + math.cos(time * 0.19) * 28,
      ),
      200,
      const Color(0xFF38D39F),
      0.032,
    );
  }

  void _radialGlow(
      Canvas canvas, Offset center, double radius, Color color, double opacity) {
    final paint = Paint()
      ..shader = RadialGradient(colors: [
        color.withValues(alpha: opacity),
        const Color(0x00000000),
      ]).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  void _drawStars(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (final s in stars) {
      final twinkle = (math.sin(time * s.twinkleSpeed + s.phase) + 1) / 2;
      final opacity = s.baseOpacity * (0.3 + 0.7 * twinkle);
      paint.color = Colors.white.withValues(alpha: opacity);
      canvas.drawCircle(
        Offset(s.x * size.width, s.y * size.height),
        s.radius,
        paint,
      );
    }
  }

  void _drawParticles(Canvas canvas, Size size) {
    for (final p in particles) {
      final y = (p.y + time * p.speed * 0.018) % 1.0;
      final x = (p.x + math.sin(time * p.drift + p.phase) * 0.018) % 1.0;
      final pulse = (math.sin(time * 0.6 + p.phase) + 1) / 2;
      final opacity = p.opacity * (0.4 + 0.6 * pulse);
      final paint = Paint()
        ..color = p.color.withValues(alpha: opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2);
      canvas.drawCircle(Offset(x * size.width, y * size.height), p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(BackgroundPainter old) => old.time != time;
}
