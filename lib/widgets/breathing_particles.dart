import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Interactive particle system that expands/contracts with breathing rhythm.
class BreathingParticles extends StatefulWidget {
  final bool isRunning;
  final int phase; // 0=idle, 1=inhale, 2=hold, 3=exhale

  const BreathingParticles({
    super.key,
    required this.isRunning,
    required this.phase,
  });

  @override
  State<BreathingParticles> createState() => _BreathingParticlesState();
}

class _BreathingParticlesState extends State<BreathingParticles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_BParticle> _particles;
  final Random _rng = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 50),
    )..repeat();
    _particles = List.generate(60, (_) => _BParticle.random(_rng));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _phaseColor {
    switch (widget.phase) {
      case 1: return AppTheme.tealGlow;
      case 2: return AppTheme.indigoNeon;
      case 3: return AppTheme.saffron;
      default: return AppTheme.saffronLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        return CustomPaint(
          painter: _BreathingPainter(
            particles: _particles,
            time: DateTime.now().millisecondsSinceEpoch / 1000.0,
            isRunning: widget.isRunning,
            phase: widget.phase,
            phaseColor: _phaseColor,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _BParticle {
  double angle, distance, baseRadius, speed;

  _BParticle({
    required this.angle,
    required this.distance,
    required this.baseRadius,
    required this.speed,
  });

  factory _BParticle.random(Random rng) => _BParticle(
    angle: rng.nextDouble() * 2 * pi,
    distance: 0.2 + rng.nextDouble() * 0.3,
    baseRadius: 1.5 + rng.nextDouble() * 3,
    speed: 0.3 + rng.nextDouble() * 0.7,
  );
}

class _BreathingPainter extends CustomPainter {
  final List<_BParticle> particles;
  final double time;
  final bool isRunning;
  final int phase;
  final Color phaseColor;

  _BreathingPainter({
    required this.particles,
    required this.time,
    required this.isRunning,
    required this.phase,
    required this.phaseColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width * 0.4;

    // Expansion factor based on phase
    double expansion = 0.5;
    if (isRunning) {
      switch (phase) {
        case 1: expansion = 0.6 + 0.3 * sin(time * 0.8); break; // inhale — expanding
        case 2: expansion = 0.9; break; // hold — fully expanded
        case 3: expansion = 0.9 - 0.4 * sin(time * 0.5); break; // exhale — contracting
      }
    }

    // Central glow
    final glowPaint = Paint()
      ..color = phaseColor.withOpacity(0.08)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, maxR * expansion * 0.5);
    canvas.drawCircle(center, maxR * expansion * 0.4, glowPaint);

    for (final p in particles) {
      final angle = p.angle + time * p.speed * 0.3;
      final dist = p.distance * maxR * expansion + sin(time * p.speed + p.angle) * 8;
      final dx = center.dx + cos(angle) * dist;
      final dy = center.dy + sin(angle) * dist;

      final paint = Paint()
        ..color = phaseColor.withOpacity(0.4 + 0.3 * sin(time * p.speed))
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.baseRadius);
      canvas.drawCircle(Offset(dx, dy), p.baseRadius, paint);

      // bright core
      final core = Paint()..color = phaseColor.withOpacity(0.8);
      canvas.drawCircle(Offset(dx, dy), p.baseRadius * 0.3, core);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
