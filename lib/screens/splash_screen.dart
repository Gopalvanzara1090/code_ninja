import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'main_shell.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _ringController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const MainShell(),
            transitionsBuilder: (_, animation, __, child) =>
                FadeTransition(opacity: animation, child: child),
            transitionDuration: const Duration(milliseconds: 800),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.heroGradient),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated pulsing ring + lotus
              SizedBox(
                width: 160,
                height: 160,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer ring
                    AnimatedBuilder(
                      animation: _ringController,
                      builder: (_, __) => Container(
                        width: 140 + _pulseController.value * 20,
                        height: 140 + _pulseController.value * 20,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppTheme.saffron
                                .withOpacity(0.3 - _pulseController.value * 0.15),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    // Glow circle
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          colors: [AppTheme.saffron, AppTheme.indigoNeon],
                        ),
                        boxShadow: AppTheme.neonShadow(AppTheme.saffron, blur: 40, spread: 5),
                      ),
                      child: const Center(
                        child: Text('🪷', style: TextStyle(fontSize: 56)),
                      ),
                    ),
                  ],
                ),
              )
                  .animate()
                  .scale(duration: 800.ms, curve: Curves.easeOutBack)
                  .then()
                  .shimmer(duration: 1500.ms, color: Colors.white24),
              const SizedBox(height: 32),
              // App name
              Text(
                'MindfulIndia',
                style: GoogleFonts.poppins(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              )
                  .animate(delay: 500.ms)
                  .fadeIn(duration: 700.ms)
                  .slideY(begin: 0.4, end: 0),
              const SizedBox(height: 8),
              // Tagline
              Text(
                'आपका दोस्त, आपका साथी 🤝',
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  color: AppTheme.saffronLight,
                  fontStyle: FontStyle.italic,
                ),
              ).animate(delay: 900.ms).fadeIn(duration: 600.ms),
              const SizedBox(height: 12),
              Text(
                'Anonymous • Safe • Hinglish',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  color: Colors.white30,
                  letterSpacing: 2,
                ),
              ).animate(delay: 1200.ms).fadeIn(duration: 600.ms),
              const SizedBox(height: 50),
              // Loading
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppTheme.saffron.withOpacity(0.6),
                ),
              ).animate(delay: 1400.ms).fadeIn(),
            ],
          ),
        ),
      ),
    );
  }
}
