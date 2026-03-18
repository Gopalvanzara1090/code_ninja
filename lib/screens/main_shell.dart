import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_gradient_bg.dart';
import '../widgets/floating_particles.dart';
import 'home_screen.dart';
import 'chat_screen.dart';
import 'mood_screen.dart';
import 'assessment_screen.dart';
import 'resources_screen.dart';
import 'dil_ki_baat_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  late final List<Widget> _screens = [
    HomeScreen(onNavigate: (idx) => setState(() => _currentIndex = idx)),
    const ChatScreen(),
    const DilKiBaatScreen(),
    const MoodScreen(),
    const AssessmentScreen(),
    const ResourcesScreen(),
  ];

  static const _navItems = [
    (icon: Icons.home_rounded, activeIcon: Icons.home_rounded, label: 'Home'),
    (icon: Icons.chat_bubble_outline_rounded, activeIcon: Icons.chat_bubble_rounded, label: 'Chat'),
    (icon: Icons.favorite_outline_rounded, activeIcon: Icons.favorite_rounded, label: 'Dil Ki\nBaat'),
    (icon: Icons.mood_rounded, activeIcon: Icons.mood_rounded, label: 'Mood'),
    (icon: Icons.psychology_outlined, activeIcon: Icons.psychology_rounded, label: 'Assess'),
    (icon: Icons.menu_book_outlined, activeIcon: Icons.menu_book_rounded, label: 'Help'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background gradient + particles
          const AnimatedGradientBg(child: SizedBox.expand()),
          const FloatingParticles(count: 15),
          // Content
          IndexedStack(index: _currentIndex, children: _screens),
        ],
      ),
      extendBody: true,
      bottomNavigationBar: _buildFloatingNav(context),
    );
  }

  Widget _buildFloatingNav(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.cardDark.withOpacity(0.85),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.glassBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppTheme.saffron.withOpacity(0.08),
            blurRadius: 30,
            spreadRadius: 2,
            offset: const Offset(0, -4),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_navItems.length, (i) {
            final item = _navItems[i];
            final selected = _currentIndex == i;
            return GestureDetector(
              onTap: () => setState(() => _currentIndex = i),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOut,
                padding: EdgeInsets.symmetric(
                  horizontal: selected ? 12 : 8,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? AppTheme.saffron.withOpacity(0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      child: Icon(
                        selected ? item.activeIcon : item.icon,
                        color: selected ? AppTheme.saffron : Colors.white38,
                        size: selected ? 24 : 22,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.label,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 9,
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w400,
                        color: selected ? AppTheme.saffron : Colors.white30,
                        height: 1.1,
                      ),
                    ),
                    // Neon dot indicator
                    if (selected)
                      Container(
                        margin: const EdgeInsets.only(top: 3),
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.saffron,
                          boxShadow: AppTheme.neonShadow(AppTheme.saffron, blur: 8, spread: 1),
                        ),
                      )
                    else
                      const SizedBox(height: 7),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
