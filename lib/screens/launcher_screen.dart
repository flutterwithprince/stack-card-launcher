import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../models/card_model.dart';
import '../painters/background_painter.dart';
import '../widgets/app_card_widget.dart';
import 'fullscreen_card_screen.dart';

// ─── State machine ────────────────────────────────────────────────────────────

enum _StackState { collapsed, expanding, expanded, collapsing }

// ─── Layout helpers (package-private) ────────────────────────────────────────

List<Offset> _expandedPositions(int count) => List.generate(count, (i) {
      final t = count > 1 ? i / (count - 1) : 0.5;
      final angle = (t - 0.5) * math.pi * 0.68;
      const r = 230.0;
      return Offset(math.sin(angle) * r, -math.cos(angle) * r * 0.28 + 60);
    });

List<double> _expandedRotations(int count) => List.generate(count, (i) {
      final t = count > 1 ? i / (count - 1) : 0.5;
      return (t - 0.5) * 20.0;
    });

List<double> _expandedScales(int count) => List.generate(count, (i) {
      final t = count > 1 ? i / (count - 1) : 0.5;
      return 1.0 - (t - 0.5).abs() * 0.10;
    });

// ─── Screen ───────────────────────────────────────────────────────────────────

class LauncherScreen extends StatefulWidget {
  const LauncherScreen({super.key});
  @override
  State<LauncherScreen> createState() => _LauncherScreenState();
}

class _LauncherScreenState extends State<LauncherScreen>
    with TickerProviderStateMixin {
  static const int _cardCount = 6;
  final List<CardModel> _cards = defaultCards;
  _StackState _state = _StackState.collapsed;

  // Background time
  late final AnimationController _bgCtrl;

  // Main stack expand / collapse (1 200 ms per spec)
  late final AnimationController _stackCtrl;

  // Micro-vibration on first tap
  late final AnimationController _vibrateCtrl;

  // Per-card continuous float
  late final List<AnimationController> _floatCtrl;

  // Dim overlay when expanded
  late final AnimationController _dimCtrl;

  // Particles & stars (seeded for determinism)
  late final List<Particle> _particles;
  late final List<Star> _stars;
  final math.Random _rng = math.Random(7);

  // ── Layout constants ────────────────────────────────────────────────────────

  // Positions of each card when fully expanded (centred on origin).
  // Fan spans −60° … +60° around 12 o'clock.

  // ── Float parameters (different for each card) ──────────────────────────────
  static const List<int>    _floatMs      = [3200, 2750, 3600, 3050, 2500, 3400];
  static const List<double> _floatAmplX   = [-4.5,  5.0, -3.5,  6.0, -5.0,  4.0];
  static const List<double> _floatAmplY   = [ 5.0, -4.0,  6.0, -5.5,  4.5, -6.0];
  static const List<double> _floatAmplRot = [ 1.2, -1.5,  0.9, -1.8,  1.4, -1.0];

  @override
  void initState() {
    super.initState();

    _particles = generateParticles(_rng, 50);
    _stars     = generateStars(_rng, 80);

    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat();

    _stackCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _vibrateCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );

    _floatCtrl = List.generate(_cardCount, (i) =>
      AnimationController(
        vsync: this,
        duration: Duration(milliseconds: _floatMs[i]),
      )..repeat(reverse: true),
    );

    _dimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    _stackCtrl.dispose();
    _vibrateCtrl.dispose();
    _dimCtrl.dispose();
    for (final c in _floatCtrl) {
      c.dispose();
    }
    super.dispose();
  }

  // ── Interaction handlers ─────────────────────────────────────────────────────

  Future<void> _onStackTap() async {
    if (_state != _StackState.collapsed) return;
    HapticFeedback.lightImpact();

    // Phase 1 – micro vibrate
    await _vibrateCtrl.forward(from: 0);
    _vibrateCtrl.reset();

    HapticFeedback.mediumImpact();

    setState(() => _state = _StackState.expanding);
    _dimCtrl.forward();
    await _stackCtrl.forward();
    setState(() => _state = _StackState.expanded);
  }

  Future<void> _onCardTap(int index) async {
    if (_state != _StackState.expanded) return;
    HapticFeedback.selectionClick();

    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration:        const Duration(milliseconds: 540),
        reverseTransitionDuration: const Duration(milliseconds: 420),
        pageBuilder: (ctx, animation, _) =>
            FullscreenCardScreen(model: _cards[index]),
        transitionsBuilder: (ctx, animation, secondaryAnimation, child) {
          final curve = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curve,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curve),
              child: child,
            ),
          );
        },
      ),
    );

    // Collapse the stack after returning from fullscreen
    if (mounted) await _collapseStack();
  }

  Future<void> _collapseStack() async {
    if (_state == _StackState.collapsing || _state == _StackState.collapsed) {
      return;
    }
    setState(() => _state = _StackState.collapsing);
    HapticFeedback.lightImpact();
    _dimCtrl.reverse();
    await _stackCtrl.reverse();
    setState(() => _state = _StackState.collapsed);
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        // Tap on background to collapse
        onTap: _state == _StackState.expanded ? _collapseStack : null,
        behavior: HitTestBehavior.translucent,
        child: Stack(
          children: [
            // ── Animated background ──────────────────────────────────────
            Positioned.fill(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _bgCtrl,
                  builder: (_, __) => CustomPaint(
                    painter: BackgroundPainter(
                      time: _bgCtrl.value * 40,
                      particles: _particles,
                      stars: _stars,
                    ),
                  ),
                ),
              ),
            ),

            // ── Dark overlay (expanded state) ────────────────────────────
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _dimCtrl,
                  builder: (_, __) => ColoredBox(
                    color: Colors.black.withValues(
                      alpha: _dimCtrl.value * 0.45,
                    ),
                  ),
                ),
              ),
            ),

            // ── Card stack ───────────────────────────────────────────────
            Positioned.fill(
              child: _CardStack(
                cards: _cards,
                state: _state,
                stackCtrl: _stackCtrl,
                vibrateCtrl: _vibrateCtrl,
                floatCtrl: _floatCtrl,
                floatAmplX: _floatAmplX,
                floatAmplY: _floatAmplY,
                floatAmplRot: _floatAmplRot,
                onStackTap: _onStackTap,
                onCardTap: _onCardTap,
              ),
            ),

            // ── Hint label ───────────────────────────────────────────────
            Positioned(
              bottom: 52,
              left: 0,
              right: 0,
              child: AnimatedOpacity(
                opacity: _state == _StackState.collapsed ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 350),
                child: const _HintLabel(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Card stack widget ────────────────────────────────────────────────────────

class _CardStack extends StatelessWidget {
  final List<CardModel>             cards;
  final _StackState                 state;
  final AnimationController         stackCtrl;
  final AnimationController         vibrateCtrl;
  final List<AnimationController>   floatCtrl;
  final List<double>                floatAmplX;
  final List<double>                floatAmplY;
  final List<double>                floatAmplRot;
  final VoidCallback                onStackTap;
  final void Function(int)          onCardTap;

  static const int _count = 6;

  const _CardStack({
    required this.cards,
    required this.state,
    required this.stackCtrl,
    required this.vibrateCtrl,
    required this.floatCtrl,
    required this.floatAmplX,
    required this.floatAmplY,
    required this.floatAmplRot,
    required this.onStackTap,
    required this.onCardTap,
  });

  static final List<Offset> _expPos = _expandedPositions(_count);
  static final List<double> _expRot = _expandedRotations(_count);
  static final List<double> _expScl = _expandedScales(_count);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([stackCtrl, vibrateCtrl, ...floatCtrl]),
      builder: (context, _) {
        final p = CurvedAnimation(
          parent: stackCtrl,
          curve: Curves.easeOutCubic,
        ).value;

        return Center(
          child: SizedBox(
            width: 320,
            height: 420,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Draw from bottom of stack to top so top card is on top
                for (int raw = _count - 1; raw >= 0; raw--)
                  _buildCard(context, raw, p),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCard(BuildContext context, int index, double p) {
    // Collapsed layout
    const stackStepY = 9.0;
    const stackScaleDrop = 0.03;
    const stackOpacityDrop = 0.12;

    final collapsedY     = index * stackStepY;
    final collapsedScale = 1.0 - index * stackScaleDrop;
    final collapsedOpacity = (1.0 - index * stackOpacityDrop).clamp(0.0, 1.0);
    final collapsedRotDeg = index * 0.6;

    // Expanded layout
    final expOffset    = _expPos[index];
    final expRotDeg    = _expRot[index];
    final expScale     = _expScl[index];

    // Per-card stagger: earlier cards animate first (lower index = top card)
    final stagger = (_count - 1 - index) * 0.05;
    final rawProgress = ((p - stagger) / (1.0 - stagger)).clamp(0.0, 1.0);
    final springP = Curves.easeOutBack.transform(rawProgress);

    // Interpolated transform
    final tx = expOffset.dx * springP;
    final ty = collapsedY * (1 - p) + expOffset.dy * springP;
    final rotDeg =
        collapsedRotDeg + (expRotDeg - collapsedRotDeg) * springP;
    final scale = collapsedScale + (expScale - collapsedScale) * p;
    final opacity = collapsedOpacity + (1.0 - collapsedOpacity) * p;

    // Micro-vibration (top card only, before expansion)
    final vibrate = index == 0 && p < 0.01
        ? math.sin(vibrateCtrl.value * math.pi * 10) * 3.5
        : 0.0;

    // Floating offset (kicks in when nearly fully expanded)
    final floatFactor = ((p - 0.82) / 0.18).clamp(0.0, 1.0);
    final fCtrl = floatCtrl[index];
    final floatX   = floatAmplX[index]   * fCtrl.value * floatFactor;
    final floatY   = floatAmplY[index]   * fCtrl.value * floatFactor;
    final floatRot = floatAmplRot[index] * fCtrl.value * floatFactor;

    final totalRotRad = (rotDeg + floatRot) * math.pi / 180;

    // Hit-test: tapping collapsed stack triggers expansion; tapping
    // individual card in expanded state opens fullscreen.
    final onTap = state == _StackState.collapsed
        ? (index == 0 ? onStackTap : null) // only top card is tappable when collapsed
        : () => onCardTap(index);

    return Positioned(
      // Anchor to centre of the SizedBox (210 = half of 420)
      top: 210 - 91, // 91 = half card height (182/2)
      left: 0,
      right: 0,
      child: Transform.translate(
        offset: Offset(tx + floatX, ty + vibrate + floatY),
        child: Transform.rotate(
          angle: totalRotRad,
          child: Transform.scale(
            scale: scale,
            child: Opacity(
              opacity: opacity,
              child: GestureDetector(
                onTap: onTap,
                child: RepaintBoundary(
                  child: AppCardWidget(
                    model: cards[index],
                    graphProgress: p,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Hint label ───────────────────────────────────────────────────────────────

class _HintLabel extends StatelessWidget {
  const _HintLabel();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.secondaryText.withValues(alpha: 0.35),
            ),
          ),
          child: const Icon(
            Icons.touch_app_rounded,
            color: AppColors.secondaryText,
            size: 17,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Tap stack to expand',
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 13,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }
}
