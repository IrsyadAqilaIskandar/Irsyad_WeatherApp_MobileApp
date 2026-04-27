import 'dart:math';
import 'package:flutter/material.dart';
import 'weather_model.dart';

class WeatherAnimationWidget extends StatelessWidget {
  final WeatherCondition condition;
  const WeatherAnimationWidget({super.key, required this.condition});

  @override
  Widget build(BuildContext context) {
    switch (condition) {
      case WeatherCondition.thunderstorm:
        return const ThunderstormAnimation();
      case WeatherCondition.rain:
        return const RainAnimation(intensity: 1.0);
      case WeatherCondition.drizzle:
        return const RainAnimation(intensity: 0.4);
      case WeatherCondition.snow:
        return const SnowAnimation();
      case WeatherCondition.atmosphere:
        return const HazeAnimation();
      case WeatherCondition.clearDay:
        return const SunAnimation();
      case WeatherCondition.clearNight:
        return const NightAnimation();
      case WeatherCondition.cloudyPartly:
        return const CloudAnimation(cloudCount: 2, opacity: 0.85);
      case WeatherCondition.cloudyMostly:
        return const CloudAnimation(cloudCount: 4, opacity: 0.95);
    }
  }
}

// ─── SUN ──────────────────────────────────────────────
class SunAnimation extends StatefulWidget {
  const SunAnimation({super.key});
  @override
  State<SunAnimation> createState() => _SunAnimationState();
}

class _SunAnimationState extends State<SunAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _rotate;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _rotate = Tween<double>(begin: 0, end: 2 * pi).animate(_ctrl);
    _pulse = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Center(
        child: ScaleTransition(
          scale: _pulse,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // outer glow
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.yellow.withOpacity(0.3),
                      Colors.orange.withOpacity(0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              // rays
              Transform.rotate(
                angle: _rotate.value,
                child: CustomPaint(
                  size: const Size(120, 120),
                  painter: SunRaysPainter(),
                ),
              ),
              // sun body
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [Color(0xFFFFE566), Color(0xFFFFB800)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x66FFD700),
                      blurRadius: 24,
                      spreadRadius: 4,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SunRaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xAAFFD700)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final center = Offset(size.width / 2, size.height / 2);
    for (int i = 0; i < 12; i++) {
      final angle = (i * 30) * pi / 180;
      final start = Offset(
        center.dx + cos(angle) * 40,
        center.dy + sin(angle) * 40,
      );
      final end = Offset(
        center.dx + cos(angle) * 56,
        center.dy + sin(angle) * 56,
      );
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── CLOUDS ───────────────────────────────────────────
class CloudAnimation extends StatefulWidget {
  final int cloudCount;
  final double opacity;
  const CloudAnimation({
    super.key,
    required this.cloudCount,
    required this.opacity,
  });
  @override
  State<CloudAnimation> createState() => _CloudAnimationState();
}

class _CloudAnimationState extends State<CloudAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final offset = _ctrl.value * 20 - 10;
        return Stack(
          children: [
            if (widget.cloudCount >= 1)
              Positioned(
                top: 30,
                left: 20 + offset,
                child: _buildCloud(110, 55, widget.opacity),
              ),
            if (widget.cloudCount >= 2)
              Positioned(
                top: 60,
                right: 10 - offset * 0.5,
                child: _buildCloud(90, 45, widget.opacity * 0.9),
              ),
            if (widget.cloudCount >= 3)
              Positioned(
                top: 15,
                right: 50 + offset * 0.7,
                child: _buildCloud(70, 35, widget.opacity * 0.7),
              ),
            if (widget.cloudCount >= 4)
              Positioned(
                top: 80,
                left: 60 - offset,
                child: _buildCloud(100, 50, widget.opacity * 0.8),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCloud(double w, double h, double opacity) {
    return Opacity(
      opacity: opacity,
      child: CustomPaint(
        size: Size(w, h),
        painter: CloudPainter(),
      ),
    );
  }
}

class CloudPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    final w = size.width;
    final h = size.height;

    path.moveTo(w * 0.1, h * 0.7);
    path.quadraticBezierTo(w * 0.0, h * 0.4, w * 0.2, h * 0.4);
    path.quadraticBezierTo(w * 0.15, h * 0.1, w * 0.4, h * 0.15);
    path.quadraticBezierTo(w * 0.45, h * 0.0, w * 0.6, h * 0.1);
    path.quadraticBezierTo(w * 0.8, h * 0.0, w * 0.85, h * 0.25);
    path.quadraticBezierTo(w * 1.0, h * 0.25, w * 0.95, h * 0.55);
    path.quadraticBezierTo(w * 1.0, h * 0.7, w * 0.85, h * 0.7);
    path.lineTo(w * 0.1, h * 0.7);
    path.close();

    // shadow
    final shadowPaint = Paint()
      ..color = Colors.black12
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawPath(path.shift(const Offset(2, 3)), shadowPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── RAIN ────────────────────────────────────────────
class RainAnimation extends StatefulWidget {
  final double intensity;
  const RainAnimation({super.key, required this.intensity});
  @override
  State<RainAnimation> createState() => _RainAnimationState();
}

class _RainAnimationState extends State<RainAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final _rng = Random(42);
  late List<_RainDrop> _drops;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();

    final count = (30 * widget.intensity).round();
    _drops = List.generate(count, (i) => _RainDrop(_rng));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Stack(
        children: [
          // clouds above
          const CloudAnimation(cloudCount: 3, opacity: 0.95),
          // rain drops
          ..._drops.map((d) {
            final progress = (_ctrl.value + d.offset) % 1.0;
            return Positioned(
              left: d.x * MediaQuery.of(context).size.width,
              top: progress * (MediaQuery.of(context).size.height * 0.6) + 80,
              child: Opacity(
                opacity: (1 - progress) * 0.7,
                child: Container(
                  width: d.width,
                  height: d.length,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: Colors.lightBlue.withOpacity(0.7),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _RainDrop {
  final double x;
  final double offset;
  final double width;
  final double length;

  _RainDrop(Random rng)
      : x = rng.nextDouble(),
        offset = rng.nextDouble(),
        width = rng.nextDouble() * 1.5 + 1,
        length = rng.nextDouble() * 14 + 8;
}

// ─── SNOW ────────────────────────────────────────────
class SnowAnimation extends StatefulWidget {
  const SnowAnimation({super.key});
  @override
  State<SnowAnimation> createState() => _SnowAnimationState();
}

class _SnowAnimationState extends State<SnowAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final _rng = Random(99);
  late List<_Snowflake> _flakes;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    _flakes = List.generate(25, (i) => _Snowflake(_rng));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Stack(
        children: _flakes.map((f) {
          final progress = (_ctrl.value + f.offset) % 1.0;
          final wobble = sin(progress * 2 * pi * 2 + f.wobblePhase) * 15;
          return Positioned(
            left: f.x * w + wobble,
            top: progress * (h * 0.75) + 20,
            child: Opacity(
              opacity: (0.4 + f.size * 0.3),
              child: Container(
                width: f.size * 8,
                height: f.size * 8,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _Snowflake {
  final double x;
  final double offset;
  final double size;
  final double wobblePhase;

  _Snowflake(Random rng)
      : x = rng.nextDouble(),
        offset = rng.nextDouble(),
        size = rng.nextDouble() * 0.6 + 0.4,
        wobblePhase = rng.nextDouble() * 2 * pi;
}

// ─── THUNDERSTORM ─────────────────────────────────────
class ThunderstormAnimation extends StatefulWidget {
  const ThunderstormAnimation({super.key});
  @override
  State<ThunderstormAnimation> createState() => _ThunderstormAnimationState();
}

class _ThunderstormAnimationState extends State<ThunderstormAnimation>
    with TickerProviderStateMixin {
  late AnimationController _rainCtrl;
  late AnimationController _lightningCtrl;
  late Animation<double> _lightningOpacity;
  final _rng = Random(55);
  late List<_RainDrop> _drops;

  @override
  void initState() {
    super.initState();
    _rainCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat();

    _drops = List.generate(40, (i) => _RainDrop(_rng));

    _lightningCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _lightningOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _lightningCtrl, curve: Curves.easeInOut),
    );

    _scheduleLightning();
  }

  void _scheduleLightning() async {
    while (mounted) {
      await Future.delayed(Duration(seconds: _rng.nextInt(4) + 2));
      if (!mounted) return;
      await _lightningCtrl.forward();
      await Future.delayed(const Duration(milliseconds: 80));
      if (!mounted) return;
      await _lightningCtrl.reverse();
      await Future.delayed(const Duration(milliseconds: 120));
      if (!mounted) return;
      await _lightningCtrl.forward();
      await Future.delayed(const Duration(milliseconds: 60));
      if (!mounted) return;
      _lightningCtrl.reverse();
    }
  }

  @override
  void dispose() {
    _rainCtrl.dispose();
    _lightningCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;
    return Stack(
      children: [
        // lightning flash overlay
        AnimatedBuilder(
          animation: _lightningOpacity,
          builder: (_, __) => Opacity(
            opacity: _lightningOpacity.value * 0.25,
            child: Container(color: Colors.white),
          ),
        ),
        // dark clouds
        const CloudAnimation(cloudCount: 4, opacity: 0.85),
        // lightning bolt
        AnimatedBuilder(
          animation: _lightningOpacity,
          builder: (_, __) => Opacity(
            opacity: _lightningOpacity.value,
            child: Positioned(
              top: 100,
              left: w * 0.45,
              child: CustomPaint(
                size: const Size(40, 120),
                painter: LightningPainter(),
              ),
            ),
          ),
        ),
        // heavy rain
        AnimatedBuilder(
          animation: _rainCtrl,
          builder: (_, __) => Stack(
            children: _drops.map((d) {
              final progress = (_rainCtrl.value + d.offset) % 1.0;
              return Positioned(
                left: d.x * w,
                top: progress * (h * 0.6) + 90,
                child: Opacity(
                  opacity: (1 - progress) * 0.6,
                  child: Container(
                    width: d.width,
                    height: d.length + 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: Colors.blueGrey.shade200.withOpacity(0.8),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class LightningPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFFF88)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final glowPaint = Paint()
      ..color = Colors.yellow.withOpacity(0.4)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final path = Path()
      ..moveTo(size.width * 0.6, 0)
      ..lineTo(size.width * 0.35, size.height * 0.45)
      ..lineTo(size.width * 0.6, size.height * 0.45)
      ..lineTo(size.width * 0.25, size.height);

    canvas.drawPath(path, glowPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── HAZE / ATMOSPHERE ────────────────────────────────
class HazeAnimation extends StatefulWidget {
  const HazeAnimation({super.key});
  @override
  State<HazeAnimation> createState() => _HazeAnimationState();
}

class _HazeAnimationState extends State<HazeAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Stack(
        children: List.generate(5, (i) {
          final offset = i * 0.2;
          final progress = (_ctrl.value + offset) % 1.0;
          return Positioned(
            top: 30.0 + i * 40,
            left: -30 + progress * 60,
            right: -30 - progress * 40,
            child: Container(
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: Colors.white.withOpacity(0.12 + i * 0.02),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ─── NIGHT ────────────────────────────────────────────
class NightAnimation extends StatefulWidget {
  const NightAnimation({super.key});
  @override
  State<NightAnimation> createState() => _NightAnimationState();
}

class _NightAnimationState extends State<NightAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final _rng = Random(7);
  late List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _stars = List.generate(30, (i) => _Star(_rng));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Stack(
        children: [
          // Moon
          Positioned(
            top: 30,
            right: 40,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFFF9C4),
                boxShadow: [
                  BoxShadow(
                    color: Colors.yellow.withOpacity(0.3 + _ctrl.value * 0.15),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: ClipOval(
                child: Stack(
                  children: [
                    Container(color: const Color(0xFFFFF9C4)),
                    Positioned(
                      top: 8,
                      left: 14,
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF1a1a4e),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Stars
          ..._stars.map((s) {
            final twinkle = (sin(_ctrl.value * pi * 2 + s.phase) + 1) / 2;
            return Positioned(
              left: s.x * w,
              top: s.y * 160,
              child: Opacity(
                opacity: 0.3 + twinkle * 0.7,
                child: Container(
                  width: s.size,
                  height: s.size,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _Star {
  final double x;
  final double y;
  final double size;
  final double phase;

  _Star(Random rng)
      : x = rng.nextDouble(),
        y = rng.nextDouble(),
        size = rng.nextDouble() * 2.5 + 1,
        phase = rng.nextDouble() * 2 * pi;
}
