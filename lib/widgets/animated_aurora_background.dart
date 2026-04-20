import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';

class AnimatedAuroraBackground extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const AnimatedAuroraBackground({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  State<AnimatedAuroraBackground> createState() => _AnimatedAuroraBackgroundState();
}

class _AnimatedAuroraBackgroundState extends State<AnimatedAuroraBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 14))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _AuroraPainter(t: _c.value)),
            // This overlay keeps text readable while still showing motion
            Container(color: const Color(0xFF070A12).withValues(alpha: 0.40)),
            widget.child,
          ],
        );
      },
    );
  }
}

class _AuroraPainter extends CustomPainter {
  final double t;
  const _AuroraPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    // Base background
    final bg = Paint()..color = const Color(0xFF070A12);
    canvas.drawRect(Offset.zero & size, bg);

    // Soft moving blobs
    _blob(canvas, size, phase: 0.00, color: const Color(0xFF7C5CFF), r: 0.60);
    _blob(canvas, size, phase: 0.33, color: const Color(0xFF20C3FF), r: 0.52);
    _blob(canvas, size, phase: 0.66, color: const Color(0xFFFF4FD8), r: 0.58);

    // Subtle top vignette for premium depth
    final vignette = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withValues(alpha: 0.40),
          Colors.transparent,
          Colors.black.withValues(alpha: 0.20),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, vignette);
  }

  void _blob(Canvas canvas, Size size, {required double phase, required Color color, required double r}) {
    final shortest = size.shortestSide;
    final radius = shortest * r;

    final x = size.width * (0.5 + 0.30 * sin(2 * pi * (t + phase)));
    final y = size.height * (0.40 + 0.22 * cos(2 * pi * (t * 1.15 + phase)));

    final center = Offset(x, y);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.42),
          color.withValues(alpha: 0.00),
        ],
      ).createShader(rect)
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 42);

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _AuroraPainter oldDelegate) => oldDelegate.t != t;
}
