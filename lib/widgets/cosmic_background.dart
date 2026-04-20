import 'dart:math';
import 'package:flutter/material.dart';

class CosmicBackground extends StatefulWidget {
  final Widget child;
  final bool enabled;

  const CosmicBackground({
    super.key,
    required this.child,
    this.enabled = true,
  });

  @override
  State<CosmicBackground> createState() => _CosmicBackgroundState();
}

class _CosmicBackgroundState extends State<CosmicBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 18))
      ..repeat();

    final rnd = Random(42);
    _stars = List.generate(140, (_) {
      return _Star(
        x: rnd.nextDouble(),
        y: rnd.nextDouble(),
        r: 0.6 + rnd.nextDouble() * 1.6,
        a: 0.15 + rnd.nextDouble() * 0.65,
        s: 0.15 + rnd.nextDouble() * 0.85,
      );
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = _c.value;

        return Stack(
          children: [
            // Base gradient
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(-0.15 + 0.3 * sin(t * 2 * pi), -0.25),
                    radius: 1.2,
                    colors: [
                      const Color(0xFF10184B),
                      const Color(0xFF070A1A),
                      const Color(0xFF050713),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),

            // Aurora glow
            Positioned.fill(
              child: Opacity(
                opacity: 0.55,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment(-0.9 + 0.4 * cos(t * 2 * pi), -1),
                      end: const Alignment(1, 1),
                      colors: [
                        cs.secondary.withValues(alpha: 0.18),
                        cs.primary.withValues(alpha: 0.14),
                        cs.tertiary.withValues(alpha: 0.12),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Stars
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: _StarPainter(
                    t: widget.enabled ? t : 0,
                    stars: _stars,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            // Planet glow bottom
            Positioned(
              left: -120,
              right: -120,
              bottom: -180,
              height: 320,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.2),
                      radius: 0.9,
                      colors: [
                        cs.primary.withValues(alpha: 0.18),
                        cs.secondary.withValues(alpha: 0.12),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.35, 1.0],
                    ),
                  ),
                ),
              ),
            ),

            // App content
            Positioned.fill(child: widget.child),
          ],
        );
      },
    );
  }
}

class _Star {
  final double x;
  final double y;
  final double r;
  final double a;
  final double s;

  const _Star({
    required this.x,
    required this.y,
    required this.r,
    required this.a,
    required this.s,
  });
}

class _StarPainter extends CustomPainter {
  final double t; // 0..1
  final List<_Star> stars;
  final Color color;

  _StarPainter({
    required this.t,
    required this.stars,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..style = PaintingStyle.fill;

    for (final s in stars) {
      final dy = (s.y + t * 0.06 * s.s) % 1.0;
      final dx = (s.x + t * 0.02 * s.s) % 1.0;

      final o = Offset(dx * size.width, dy * size.height);
      p.color = color.withValues(alpha: s.a);
      canvas.drawCircle(o, s.r, p);
    }
  }

  @override
  bool shouldRepaint(covariant _StarPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.stars != stars;
}
