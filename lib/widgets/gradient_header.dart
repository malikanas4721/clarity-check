import 'package:flutter/material.dart';

class GradientHeader extends StatelessWidget {
  final Widget child;
  const GradientHeader({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cs.primary.withOpacity(0.18),
            cs.tertiary.withOpacity(0.12),
            cs.secondary.withOpacity(0.12),
          ],
        ),
      ),
      child: child,
    );
  }
}
