import 'dart:math' as math;
import 'package:flutter/material.dart';

class HeaderOrb extends StatefulWidget {
  const HeaderOrb({
    super.key,
    required this.userName,
    required this.subline,
    required this.level,
    required this.onOrbTap,
  });

  final String userName;
  final String subline;
  final int level;
  final VoidCallback onOrbTap;

  @override
  State<HeaderOrb> createState() => _HeaderOrbState();
}

class _HeaderOrbState extends State<HeaderOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Orb: purple
    const orbNeon = Color(0xFFB400FF);
    const orbNeon2 = Color.fromARGB(255, 101, 38, 202);

    // Satellites: neon blue
    const satelliteNeon = Color(0xFF00B7FF);

    const orbSize = 132.0;

    return SizedBox(
      height: 106,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Header card
          Positioned(
            left: 86,
            right: 0,
            top: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(58, 16, 14, 16),
              decoration: BoxDecoration(
                color: const Color(0xFF0D0718),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: orbNeon.withOpacity(0.35)),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 18,
                    spreadRadius: 1,
                    color: orbNeon2.withOpacity(0.18),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.userName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.subline,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.78),
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      height: 1.0,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Orb + orbiting satellites + lightning
          Positioned(
            left: -10,
            top: -18,
            child: GestureDetector(
              onTap: widget.onOrbTap,
              child: SizedBox(
                width: orbSize,
                height: orbSize,
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (context, _) {
                    final level = widget.level <= 0 ? 1 : widget.level;
                    final rotation = _ctrl.value * 2 * math.pi;

                    // Lightning count after level 50
                    // Level 51-60 => 1 bolt, 61-70 => 2 bolts ... etc
                    final bolts = level <= 50 ? 0 : ((level - 50) / 5).ceil();

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // Lightning layer (between satellites / around orb)
                        if (bolts > 0)
                          CustomPaint(
                            size: const Size(orbSize, orbSize),
                            painter: _LightningPainter(
                              seed: level,
                              progress: _ctrl.value,
                              boltCount: bolts,
                              //color: orbNeon, // lightning = purple power
                            ),
                          ),

                        // Orbiting satellites ring (neon blue)
                        Transform.rotate(
                          angle: rotation,
                          child: _SatelliteRing(
                            count: level,
                            orbRadius: orbSize / 2,
                            color: satelliteNeon,
                          ),
                        ),

                        // Subtle pulsing halo (purple)
                        _PulsingGlow(progress: _ctrl.value, color: orbNeon),

                        // Orb core (purple)
                        Container(
                          width: orbSize,
                          height: orbSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                orbNeon.withOpacity(0.98),
                                orbNeon2.withOpacity(0.75),
                                const Color(0xFF0D0718),
                              ],
                              stops: const [0.0, 0.62, 1.0],
                            ),
                            boxShadow: [
                              BoxShadow(
                                blurRadius: 30,
                                spreadRadius: 6,
                                color: orbNeon.withOpacity(0.40),
                              ),
                            ],
                            border: Border.all(
                              color: Colors.white.withOpacity(0.38),
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'LEVEL',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.82),
                                    fontWeight: FontWeight.w900,
                                    fontSize: 11,
                                    height: 1.0,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '$level',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 30,
                                    height: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'TAP',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.72),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 10,
                                    height: 1.0,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Satellites laid out around the orb. Parent rotates them, so they orbit.
class _SatelliteRing extends StatelessWidget {
  const _SatelliteRing({
    required this.count,
    required this.orbRadius,
    required this.color,
  });

  final int count;
  final double orbRadius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ringRadius = orbRadius + 12;

    return SizedBox(
      width: orbRadius * 2,
      height: orbRadius * 2,
      child: Stack(
        alignment: Alignment.center,
        children: List.generate(count, (i) {
          final angle = (2 * math.pi / count) * i;

          // Slight size variation so it feels alive
          final t = i % 9;
          final size = switch (t) {
            0 => 7.0,
            1 => 6.5,
            2 => 6.0,
            3 => 7.5,
            4 => 6.0,
            5 => 6.8,
            6 => 5.8,
            7 => 6.2,
            _ => 6.0,
          };

          final dx = math.cos(angle) * ringRadius;
          final dy = math.sin(angle) * ringRadius;

          return Transform.translate(
            offset: Offset(dx, dy),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.95),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 12,
                    spreadRadius: 2,
                    color: color.withOpacity(0.85),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Purple halo pulse behind everything.
class _PulsingGlow extends StatelessWidget {
  const _PulsingGlow({required this.progress, required this.color});
  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final pulse = 0.16 + (math.sin(progress * 2 * math.pi) + 1) * 0.08;

    return Container(
      width: 132,
      height: 132,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            blurRadius: 34,
            spreadRadius: 10,
            color: color.withOpacity(pulse),
          ),
        ],
      ),
    );
  }
}

/// Lightning painter: draws flickering bolts between random points around the orb.
class _LightningPainter extends CustomPainter {
  _LightningPainter({
    required this.seed,
    required this.progress,
    required this.boltCount,
  });

  final int seed;
  final double progress; // 0..1
  final int boltCount;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);

    final rOuter = size.shortestSide * 0.46;
    final rInner = size.shortestSide * 0.28;

    final frameSalt = (progress * 1000).floor();
    final rnd = math.Random(seed ^ frameSalt);

    for (int b = 0; b < boltCount; b++) {
      // 🔹 Random neon-blue lightning color
      final blueIntensity = 180 + rnd.nextInt(75); // 180–255
      final lightningColor = Color.fromARGB(255, 0, blueIntensity, 255);

      final glowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..color = lightningColor.withOpacity(0.25);

      final boltPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..color = lightningColor.withOpacity(0.95);

      final a1 = rnd.nextDouble() * 2 * math.pi;
      final a2 = (a1 + (0.6 + rnd.nextDouble() * 1.2)) % (2 * math.pi);

      final r1 = rInner + rnd.nextDouble() * (rOuter - rInner);
      final r2 = rInner + rnd.nextDouble() * (rOuter - rInner);

      final p1 = Offset(c.dx + math.cos(a1) * r1, c.dy + math.sin(a1) * r1);
      final p2 = Offset(c.dx + math.cos(a2) * r2, c.dy + math.sin(a2) * r2);

      final path = _zigzagBolt(p1, p2, rnd, segments: 6 + rnd.nextInt(5));

      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, boltPaint);
    }
  }

  Path _zigzagBolt(
    Offset start,
    Offset end,
    math.Random rnd, {
    required int segments,
  }) {
    final path = Path()..moveTo(start.dx, start.dy);

    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;

    final len = math.sqrt(dx * dx + dy * dy).clamp(1.0, 9999.0);
    final nx = -dy / len;
    final ny = dx / len;

    for (int i = 1; i < segments; i++) {
      final t = i / segments;
      final base = Offset(start.dx + dx * t, start.dy + dy * t);

      final strength = (1 - (2 * (t - 0.5)).abs()) * 10;
      final jitter = (rnd.nextDouble() * 2 - 1) * strength;

      path.lineTo(base.dx + nx * jitter, base.dy + ny * jitter);
    }

    path.lineTo(end.dx, end.dy);
    return path;
  }

  @override
  bool shouldRepaint(covariant _LightningPainter old) {
    return old.progress != progress ||
        old.boltCount != boltCount ||
        old.seed != seed;
  }
}
