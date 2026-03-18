import 'package:flutter/material.dart';

class AnimatedGradientBg extends StatefulWidget {
  final Widget child;
  const AnimatedGradientBg({super.key, required this.child});

  @override
  State<AnimatedGradientBg> createState() => _AnimatedGradientBgState();
}

class _AnimatedGradientBgState extends State<AnimatedGradientBg>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  static const _colors = [
    [Color(0xFF0A0A1A), Color(0xFF0D0D2B), Color(0xFF081A1A)],
    [Color(0xFF0D0D2B), Color(0xFF1A0A3D), Color(0xFF0A1A1A)],
    [Color(0xFF081A1A), Color(0xFF0D0D2B), Color(0xFF1A0A2D)],
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _lerpColor(Color a, Color b, double t) => Color.lerp(a, b, t)!;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _lerpColor(_colors[0][0], _colors[1][0], t),
                _lerpColor(_colors[0][1], _colors[1][1], t),
                _lerpColor(_colors[0][2], _colors[1][2], t),
              ],
            ),
          ),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}
