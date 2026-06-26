import 'package:flutter/material.dart';

enum StatusType { active, warning, neutral }

class CardModel {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final Color iconBgColor;
  final String statusText;
  final StatusType statusType;
  final List<double> graphData;
  final String metricValue;
  final String metricLabel;

  const CardModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.iconBgColor,
    required this.statusText,
    required this.statusType,
    required this.graphData,
    required this.metricValue,
    required this.metricLabel,
  });
}

// ─── Card data ────────────────────────────────────────────────────────────────

const _wallet = CardModel(
  id: 'wallet',
  title: 'Wallet',
  subtitle: 'Personal Finance',
  icon: Icons.account_balance_wallet_rounded,
  accentColor: Color(0xFF7C6CFF),
  iconBgColor: Color(0x267C6CFF),
  statusText: 'Synced',
  statusType: StatusType.active,
  graphData: [0.30, 0.50, 0.40, 0.70, 0.62, 0.80, 0.74, 0.90],
  metricValue: r'$4,290',
  metricLabel: 'Balance',
);

const _music = CardModel(
  id: 'music',
  title: 'Music',
  subtitle: 'Now Playing',
  icon: Icons.music_note_rounded,
  accentColor: Color(0xFFFF6B9D),
  iconBgColor: Color(0x26FF6B9D),
  statusText: 'Playing',
  statusType: StatusType.active,
  graphData: [0.60, 0.40, 0.80, 0.55, 0.90, 0.70, 0.62, 0.85],
  metricValue: '1,204',
  metricLabel: 'Songs',
);

const _photos = CardModel(
  id: 'photos',
  title: 'Photos',
  subtitle: 'Memory Gallery',
  icon: Icons.photo_rounded,
  accentColor: Color(0xFF66D9FF),
  iconBgColor: Color(0x2666D9FF),
  statusText: 'Backed up',
  statusType: StatusType.active,
  graphData: [0.20, 0.40, 0.60, 0.55, 0.72, 0.80, 0.90, 0.85],
  metricValue: '8.2K',
  metricLabel: 'Photos',
);

const _notes = CardModel(
  id: 'notes',
  title: 'Notes',
  subtitle: 'Quick Thoughts',
  icon: Icons.sticky_note_2_rounded,
  accentColor: Color(0xFFFFB347),
  iconBgColor: Color(0x26FFB347),
  statusText: '12 new',
  statusType: StatusType.warning,
  graphData: [0.50, 0.60, 0.42, 0.70, 0.55, 0.64, 0.78, 0.72],
  metricValue: '247',
  metricLabel: 'Notes',
);

const _analytics = CardModel(
  id: 'analytics',
  title: 'Analytics',
  subtitle: 'Performance Metrics',
  icon: Icons.analytics_rounded,
  accentColor: Color(0xFF38D39F),
  iconBgColor: Color(0x2638D39F),
  statusText: 'Live',
  statusType: StatusType.active,
  graphData: [0.40, 0.52, 0.70, 0.64, 0.80, 0.90, 0.85, 0.95],
  metricValue: '98.2%',
  metricLabel: 'Uptime',
);

const _travel = CardModel(
  id: 'travel',
  title: 'Travel',
  subtitle: 'Upcoming Trips',
  icon: Icons.flight_rounded,
  accentColor: Color(0xFFFF8A65),
  iconBgColor: Color(0x26FF8A65),
  statusText: '3 days',
  statusType: StatusType.warning,
  graphData: [0.30, 0.42, 0.55, 0.60, 0.52, 0.68, 0.62, 0.80],
  metricValue: '14',
  metricLabel: 'Trips',
);

const List<CardModel> defaultCards = [
  _wallet,
  _music,
  _photos,
  _notes,
  _analytics,
  _travel,
];
