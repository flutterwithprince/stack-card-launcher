import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/card_model.dart';
import '../painters/mini_graph_painter.dart';

class AppCardWidget extends StatelessWidget {
  final CardModel model;
  final double graphProgress;

  const AppCardWidget({
    super.key,
    required this.model,
    this.graphProgress = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      height: 182,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.card,
            Color.lerp(AppColors.card, model.accentColor, 0.07)!,
          ],
        ),
        border: Border.all(
          color: model.accentColor.withValues(alpha: 0.18),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: model.accentColor.withValues(alpha: 0.14),
            blurRadius: 28,
            spreadRadius: -6,
            offset: const Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Subtle top-left radial highlight
            Positioned(
              top: -50,
              left: -30,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      model.accentColor.withValues(alpha: 0.10),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Grain texture overlay
            Positioned.fill(
              child: CustomPaint(painter: _NoisePainter()),
            ),
            // Card content
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CardHeader(model: model),
                  const Spacer(),
                  _CardMetric(model: model),
                ],
              ),
            ),
            // Graph bottom-right
            Positioned(
              right: 0,
              bottom: 0,
              child: SizedBox(
                width: 130,
                height: 64,
                child: CustomPaint(
                  painter: MiniGraphPainter(
                    data: model.graphData,
                    color: model.accentColor,
                    progress: graphProgress,
                  ),
                ),
              ),
            ),
            // Gradient border shine (top edge)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      model.accentColor.withValues(alpha: 0.35),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Header row ───────────────────────────────────────────────────────────────

class _CardHeader extends StatelessWidget {
  final CardModel model;
  const _CardHeader({required this.model});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Icon
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: model.iconBgColor,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: model.accentColor.withValues(alpha: 0.22),
              width: 1,
            ),
          ),
          child: Icon(model.icon, color: model.accentColor, size: 22),
        ),
        const SizedBox(width: 12),
        // Title + subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                model.title,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                model.subtitle,
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        _StatusBadge(model: model),
      ],
    );
  }
}

// ─── Status badge ─────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final CardModel model;
  const _StatusBadge({required this.model});

  Color get _dotColor => switch (model.statusType) {
        StatusType.active  => AppColors.success,
        StatusType.warning => const Color(0xFFFFB347),
        StatusType.neutral => AppColors.secondaryText,
      };

  @override
  Widget build(BuildContext context) {
    final c = _dotColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: c.withValues(alpha: 0.28), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: c, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(
            model.statusText,
            style: TextStyle(color: c, fontSize: 10, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

// ─── Metric ───────────────────────────────────────────────────────────────────

class _CardMetric extends StatelessWidget {
  final CardModel model;
  const _CardMetric({required this.model});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          model.metricValue,
          style: TextStyle(
            color: model.accentColor,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          model.metricLabel,
          style: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 11,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

// ─── Grain overlay ────────────────────────────────────────────────────────────

class _NoisePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.025);
    const step = 3.0;
    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        // Deterministic pseudo-random grain using integer hash
        final h = ((x * 73 + y * 31) * 2.71828).floor() % 5;
        if (h == 0) canvas.drawRect(Rect.fromLTWH(x, y, 1, 1), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_NoisePainter _) => false;
}
