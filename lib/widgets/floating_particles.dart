import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FloatingParticles extends StatefulWidget {
  final int count;
  const FloatingParticles({super.key, this.count = 20});

  @override
  State<FloatingParticles> createState() => _FloatingParticlesState();
}

class _FloatingParticlesState extends State<FloatingParticles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Particle> _particles;
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    _particles = List.generate(widget.count, (_) => _Particle.random(_rng));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _ParticlePainter(_particles, _controller.value),
          size: Size.infinite,
        );
      },
    );
  }
}

class _Particle {
  double x, y, radius, speed, phase;
  Color color;

  _Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.phase,
    required this.color,
  });

  factory _Particle.random(Random rng) {
    const colors = [
      AppTheme.saffron,
      AppTheme.indigoNeon,
      AppTheme.tealGlow,
      AppTheme.saffronLight,
    ];
    return _Particle(
      x: rng.nextDouble(),
      y: rng.nextDouble(),
      radius: 2 + rng.nextDouble() * 4,
      speed: 0.2 + rng.nextDouble() * 0.5,
      phase: rng.nextDouble() * 2 * pi,
      color: colors[rng.nextInt(colors.length)],
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double tick;
  _ParticlePainter(this.particles, this.tick);

  @override
  void paint(Canvas canvas, Size size) {
    final time = tick * 2 * pi;
    for (final p in particles) {
      final dx = size.width * p.x + sin(time * p.speed + p.phase) * 20;
      final dy = size.height * p.y + cos(time * p.speed + p.phase * 0.7) * 15;
      final paint = Paint()
        ..color = p.color.withOpacity(0.3 + 0.2 * sin(time * p.speed + p.phase))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.radius * 1.5);
      canvas.drawCircle(Offset(dx, dy), p.radius, paint);
      // inner bright core
      final core = Paint()..color = p.color.withOpacity(0.6);
      canvas.drawCircle(Offset(dx, dy), p.radius * 0.4, core);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
