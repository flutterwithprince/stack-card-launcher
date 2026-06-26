import 'dart:math' as math;
import 'package:flutter/animation.dart';

abstract final class AppCurves {
  static const Curve smoothOut   = Curves.easeOutCubic;
  static const Curve smoothIn    = Curves.easeInCubic;
  static const Curve smoothInOut = Curves.easeInOutCubic;
  static const Curve overshoot   = Curves.easeOutBack;

  /// Underdamped spring that overshoots naturally.
  static final Curve springExpand  = const _SpringCurve(damping: 12, stiffness: 160);
  static final Curve springCollapse = Curves.easeInOutCubic;

  /// Gentle bounce for card lift.
  static final Curve cardLift = const _SpringCurve(damping: 18, stiffness: 220);
}

class _SpringCurve extends Curve {
  final double damping;
  final double stiffness;

  const _SpringCurve({required this.damping, required this.stiffness});

  @override
  double transformInternal(double t) {
    final d = damping;
    final s = stiffness;
    final discriminant = d * d / 4 - s;
    if (discriminant >= 0) {
      // Overdamped or critically damped
      return 1.0 - math.exp(-d * t / 2) * (1 + d * t / 2);
    }
    final w = math.sqrt(s - d * d / 4);
    return 1.0 -
        math.exp(-d * t / 2) *
            (math.cos(w * t) + (d / (2 * w)) * math.sin(w * t));
  }
}
