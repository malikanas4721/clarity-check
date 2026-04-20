import 'package:flutter/material.dart';
import 'glass_card.dart';

class ScoreGauge extends StatelessWidget {
  final int value; // 0..100
  final String title;
  final String subtitle;

  const ScoreGauge({
    super.key,
    required this.value,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final v = value.clamp(0, 100);
    final pct = v / 100.0;

    return GlassCard(
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: pct),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, val, _) {
              return SizedBox(
                height: 66,
                width: 66,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: val,
                      strokeWidth: 8,
                      backgroundColor: cs.outline.withValues(alpha: 0.25),
                      valueColor: AlwaysStoppedAnimation<Color>(cs.secondary),
                    ),
                    Center(
                      child: Text(
                        '$v',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
