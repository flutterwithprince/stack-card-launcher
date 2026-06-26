import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_colors.dart';
import '../models/card_model.dart';
import '../painters/mini_graph_painter.dart';

class FullscreenCardScreen extends StatefulWidget {
  final CardModel model;

  const FullscreenCardScreen({super.key, required this.model});

  @override
  State<FullscreenCardScreen> createState() => _FullscreenCardScreenState();
}

class _FullscreenCardScreenState extends State<FullscreenCardScreen>
    with TickerProviderStateMixin {
  late final AnimationController _revealCtrl;
  late final AnimationController _chartCtrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _chartProgress;

  @override
  void initState() {
    super.initState();

    _revealCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _chartCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _fade = CurvedAnimation(parent: _revealCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _revealCtrl, curve: Curves.easeOutCubic));

    _chartProgress = CurvedAnimation(
      parent: _chartCtrl,
      curve: Curves.easeOutCubic,
    );

    // Delay slightly so the page-enter transition finishes first
    Future.delayed(const Duration(milliseconds: 280), () {
      if (mounted) {
        _revealCtrl.forward();
        _chartCtrl.forward();
      }
    });
  }

  @override
  void dispose() {
    _revealCtrl.dispose();
    _chartCtrl.dispose();
    super.dispose();
  }

  void _close() {
    HapticFeedback.lightImpact();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.model;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background glow matching accent
          Positioned(
            top: -120,
            left: -80,
            child: Container(
              width: 450,
              height: 450,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  m.accentColor.withValues(alpha: 0.12),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _Header(model: m, onClose: _close)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                  sliver: SliverToBoxAdapter(
                    child: FadeTransition(
                      opacity: _fade,
                      child: SlideTransition(
                        position: _slide,
                        child: Column(
                          children: [
                            _StatsRow(model: m),
                            const SizedBox(height: 18),
                            _ChartCard(
                              model: m,
                              chartProgress: _chartProgress,
                            ),
                            const SizedBox(height: 18),
                            _ActivityCard(model: m),
                            const SizedBox(height: 18),
                            _ActionRow(model: m),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Header ───────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final CardModel model;
  final VoidCallback onClose;
  const _Header({required this.model, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 272,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(AppColors.card, model.accentColor, 0.18)!,
            AppColors.card,
          ],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        border: Border(
          bottom: BorderSide(
            color: model.accentColor.withValues(alpha: 0.15),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Close + badge row
            Row(
              children: [
                _CircleButton(icon: Icons.close_rounded, onTap: onClose),
                const Spacer(),
                _StatusPill(model: model),
              ],
            ),
            const Spacer(),
            // App icon
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: model.iconBgColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: model.accentColor.withValues(alpha: 0.30),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: model.accentColor.withValues(alpha: 0.28),
                    blurRadius: 22,
                    spreadRadius: -4,
                  ),
                ],
              ),
              child: Icon(model.icon, color: model.accentColor, size: 30),
            ),
            const SizedBox(height: 14),
            Text(
              model.title,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              model.subtitle,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _CircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final CardModel model;
  const _StatusPill({required this.model});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: model.accentColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: model.accentColor.withValues(alpha: 0.32)),
      ),
      child: Text(
        model.statusText,
        style: TextStyle(
          color: model.accentColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// ─── Stats row ────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final CardModel model;
  const _StatsRow({required this.model});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatTile(value: model.metricValue, label: model.metricLabel,
            color: model.accentColor, flex: 2),
        const SizedBox(width: 12),
        _StatTile(value: 'Today', label: '24h period',
            color: AppColors.secondaryText, flex: 1),
        const SizedBox(width: 12),
        _StatTile(value: '+12%', label: 'vs last wk',
            color: AppColors.success, flex: 1),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value, label;
  final Color color;
  final int flex;
  const _StatTile({
    required this.value,
    required this.label,
    required this.color,
    required this.flex,
  });

  @override
  Widget build(BuildContext context) {
    final isNeutral = color == AppColors.secondaryText;
    return Expanded(
      flex: flex,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                color: isNeutral ? AppColors.text : color,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 10.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Chart card ───────────────────────────────────────────────────────────────

class _ChartCard extends StatelessWidget {
  final CardModel model;
  final Animation<double> chartProgress;
  const _ChartCard({required this.model, required this.chartProgress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Activity',
                  style: TextStyle(
                    color: AppColors.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  )),
              const Spacer(),
              _PeriodPicker(accentColor: model.accentColor),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 110,
            child: AnimatedBuilder(
              animation: chartProgress,
              builder: (_, __) => CustomPaint(
                painter: MiniGraphPainter(
                  data: model.graphData,
                  color: model.accentColor,
                  progress: chartProgress.value,
                ),
                size: const Size(double.infinity, 110),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const ['M', 'T', 'W', 'T', 'F', 'S', 'S', '·']
                .map((d) => Text(d,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 11,
                    )))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _PeriodPicker extends StatelessWidget {
  final Color accentColor;
  const _PeriodPicker({required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardHighlight,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: ['1W', '1M', '3M'].map((t) {
          final selected = t == '1W';
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: selected
                  ? accentColor.withValues(alpha: 0.18)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              t,
              style: TextStyle(
                color: selected ? accentColor : AppColors.secondaryText,
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ─── Activity card ────────────────────────────────────────────────────────────

class _ActivityItem {
  final IconData icon;
  final String title, time, value;
  final bool positive;
  const _ActivityItem(this.icon, this.title, this.time, this.value, this.positive);
}

class _ActivityCard extends StatelessWidget {
  final CardModel model;
  const _ActivityCard({required this.model});

  List<_ActivityItem> get _items => switch (model.id) {
        'wallet' => const [
            _ActivityItem(Icons.arrow_downward_rounded, 'Salary Deposit',   '2h ago',  r'+$3,200', true),
            _ActivityItem(Icons.coffee_rounded,         'Coffee Shop',       '5h ago',  r'-$4.50',  false),
            _ActivityItem(Icons.shopping_bag_rounded,   'Online Store',      '1d ago',  r'-$89.00', false),
          ],
        'music' => const [
            _ActivityItem(Icons.play_arrow_rounded,  'Midnight Rain',       '12m ago', '3:42',     true),
            _ActivityItem(Icons.favorite_rounded,    'Added to Favorites',  '1h ago',  'Liked',    true),
            _ActivityItem(Icons.download_rounded,    'Downloaded Album',    '3h ago',  '14 songs', true),
          ],
        'analytics' => const [
            _ActivityItem(Icons.trending_up_rounded, 'Daily Active Users',  '1h ago',  '+842',    true),
            _ActivityItem(Icons.speed_rounded,       'Avg Response Time',   '2h ago',  '142ms',   true),
            _ActivityItem(Icons.error_outline_rounded,'Error Rate',         '4h ago',  '0.02%',   true),
          ],
        _ => const [
            _ActivityItem(Icons.update_rounded,       'Updated just now',  '1m ago',  'Done',    true),
            _ActivityItem(Icons.sync_rounded,         'Synced to cloud',   '15m ago', 'OK',      true),
            _ActivityItem(Icons.notifications_rounded,'New notification',   '1h ago',  '3 new',   true),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Row(
              children: [
                const Text('Recent Activity',
                    style: TextStyle(
                      color: AppColors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    )),
                const Spacer(),
                Text('See all',
                    style: TextStyle(
                      color: model.accentColor,
                      fontSize: 12.5,
                    )),
              ],
            ),
          ),
          const Divider(color: AppColors.divider, height: 1),
          ...items.asMap().entries.map((e) {
            final item = e.value;
            final isLast = e.key == items.length - 1;
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: model.accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(item.icon, color: model.accentColor, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title,
                                style: const TextStyle(
                                  color: AppColors.text,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                )),
                            Text(item.time,
                                style: const TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 11.5,
                                )),
                          ],
                        ),
                      ),
                      Text(
                        item.value,
                        style: TextStyle(
                          color: item.positive
                              ? AppColors.success
                              : const Color(0xFFFF6B6B),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  const Divider(
                    color: AppColors.divider,
                    height: 1,
                    indent: 68,
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

// ─── Action row ───────────────────────────────────────────────────────────────

class _ActionRow extends StatelessWidget {
  final CardModel model;
  const _ActionRow({required this.model});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionButton(
            label: 'Open App',
            icon: Icons.open_in_new_rounded,
            color: model.accentColor,
            filled: true,
          ),
        ),
        const SizedBox(width: 10),
        _ActionButton(
          icon: Icons.share_rounded,
          color: AppColors.secondaryText,
          square: true,
        ),
        const SizedBox(width: 8),
        _ActionButton(
          icon: Icons.more_horiz_rounded,
          color: AppColors.secondaryText,
          square: true,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String? label;
  final IconData icon;
  final Color color;
  final bool filled;
  final bool square;

  const _ActionButton({
    this.label,
    required this.icon,
    required this.color,
    this.filled = false,
    this.square = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => HapticFeedback.selectionClick(),
      child: Container(
        height: 52,
        width: square ? 52 : null,
        decoration: BoxDecoration(
          color: filled ? color : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: filled ? null : Border.all(color: AppColors.divider),
          boxShadow: filled
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.32),
                    blurRadius: 18,
                    spreadRadius: -4,
                    offset: const Offset(0, 5),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: filled ? Colors.white : color, size: 20),
            if (label != null) ...[
              const SizedBox(width: 8),
              Text(
                label!,
                style: TextStyle(
                  color: filled ? Colors.white : color,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
