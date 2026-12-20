import 'package:flutter/material.dart';
import 'package:pokedex_app/core/theme/app_colors.dart';

class StatBar extends StatelessWidget {
  const StatBar({
    required this.label,
    required this.value,
    required this.color,
    super.key,
    this.max = 255,
  });

  final String label;
  final int value;
  final Color color;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 64,
          child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$value',
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value / max),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (_, progress, _) => LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: const Color(0xFFEEEEF1),
                color: color,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// hp -> HP, special-attack -> Sp. Atk, dst.
String statLabel(String apiName) => switch (apiName) {
  'hp' => 'HP',
  'attack' => 'Attack',
  'defense' => 'Defense',
  'special-attack' => 'Sp. Atk',
  'special-defense' => 'Sp. Def',
  'speed' => 'Speed',
  _ => apiName,
};