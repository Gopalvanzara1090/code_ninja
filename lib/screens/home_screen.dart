import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../utils/daily_mantra.dart';

class HomeScreen extends StatefulWidget {
  final void Function(int) onNavigate;
  const HomeScreen({super.key, required this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _affirmationIdx = 0;
  String _mantra = 'आपका दोस्त, आपका साथी 🙏';

  static const _affirmations = [
    'तुम काफी हो। 🌸',
    'यह भी बीत जाएगा। 💙',
    'Har mushkil ek naya sabak hai.',
    'आप अकेले नहीं हैं। 🤝',
    'Himmat rakho, kal better hoga.',
    'हर दिन एक नई शुरुआत है। 🌅',
    'You are stronger than you think. 💪',
    'सपने पूरे होते हैं — बस विश्वास रखो।',
  ];

  static const _features = [
    (icon: '💬', title: 'MindBot Chat', subtitle: 'Hinglish AI dost', idx: 1, color: AppTheme.indigoNeon),
    (icon: '😊', title: 'Mood Tracker', subtitle: '7-din ka graph', idx: 3, color: AppTheme.tealGlow),
    (icon: '🧠', title: 'Stress Test', subtitle: 'PSS-10 Assessment', idx: 4, color: Color(0xFF9D4EDD)),
    (icon: '📚', title: 'Resources', subtitle: 'Helplines & Tips', idx: 5, color: AppTheme.saffron),
  ];

  @override
  void initState() {
    super.initState();
    _loadMantra();
    // Rotate affirmations
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 4));
      if (mounted) {
        setState(() => _affirmationIdx = (_affirmationIdx + 1) % _affirmations.length);
      }
      return mounted;
    });
  }

  Future<void> _loadMantra() async {
    final m = await DailyMantra.getMantra();
    if (mounted) setState(() => _mantra = m);
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            expandedHeight: 0,
            floating: true,
            snap: true,
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppTheme.saffron, AppTheme.indigoNeon],
                    ),
                    boxShadow: AppTheme.neonShadow(AppTheme.saffron, blur: 12, spread: 1),
                  ),
                  child: const Center(child: Text('🪷', style: TextStyle(fontSize: 18))),
                ),
                const SizedBox(width: 10),
                Text('MindfulIndia',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w900, fontSize: 20, color: Colors.white)),
              ],
            ),
            actions: [
              // SOS button
              Container(
                margin: const EdgeInsets.only(right: 8),
                child: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.errorRed.withOpacity(0.5), width: 1.5),
                    ),
                    child: const Text('🆘', style: TextStyle(fontSize: 16)),
                  ),
                  onPressed: () => _showCrisisSheet(context),
                  tooltip: 'SOS Helplines',
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: mediaQuery.padding.bottom + 100),
              child: Column(
                children: [
                  // ── Hero Section ──
                  _buildHero(context),
                  const SizedBox(height: 20),

                  // ── Daily Mantra ──
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: NeonGlassCard(
                      glowColor: AppTheme.saffron,
                      child: Row(
                        children: [
                          const Text('🔮', style: TextStyle(fontSize: 32)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Aaj Ka Mantra',
                                    style: GoogleFonts.poppins(
                                        fontSize: 12, color: AppTheme.saffronLight, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 4),
                                Text(_mantra,
                                    style: GoogleFonts.nunito(
                                        fontSize: 14, color: Colors.white70, height: 1.4)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.15, end: 0),
                  const SizedBox(height: 24),

                  // ── Feature Cards ──
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Explore karo 🚀',
                            style: GoogleFonts.poppins(
                                fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                        const SizedBox(height: 4),
                        Text('Aapka anonymous mental health dost',
                            style: GoogleFonts.nunito(fontSize: 13, color: Colors.white38)),
                        const SizedBox(height: 18),
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          childAspectRatio: 1.0,
                          children: _features
                              .asMap()
                              .entries
                              .map((e) => _FeatureCard(
                                    icon: e.value.icon,
                                    title: e.value.title,
                                    subtitle: e.value.subtitle,
                                    color: e.value.color,
                                    delay: e.key * 100,
                                    onTap: () => widget.onNavigate(e.value.idx),
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Dil Ki Baat CTA ──
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: NeonGlassCard(
                      glowColor: AppTheme.errorRed,
                      onTap: () => widget.onNavigate(2),
                      child: Row(
                        children: [
                          const Text('🫂', style: TextStyle(fontSize: 30)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Dil Ki Baat — Anonymous Wall',
                                    style: GoogleFonts.poppins(
                                        fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white)),
                                Text('Anonymously apni baat likho, doosron ko support do ❤️',
                                    style: GoogleFonts.nunito(fontSize: 12, color: Colors.white38)),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white24, size: 16),
                        ],
                      ),
                    ),
                  ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 24),

                  // ── Stats Row ──
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildStatsRow(),
                  ),
                  const SizedBox(height: 24),

                  // ── How it works ──
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildHowItWorks(context),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A0A3D), Color(0xFF0D2030)],
        ),
        border: Border.all(color: AppTheme.glassBorder),
        boxShadow: [
          BoxShadow(color: AppTheme.indigoNeon.withOpacity(0.1), blurRadius: 30, spreadRadius: 2),
        ],
      ),
      child: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 700),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(animation),
                child: child,
              ),
            ),
            child: Text(
              _affirmations[_affirmationIdx],
              key: ValueKey(_affirmationIdx),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ),
          const SizedBox(height: 10),
          Text('Yahan sab safe aur anonymous hai 🔒',
              style: GoogleFonts.nunito(color: Colors.white38, fontSize: 13)),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => widget.onNavigate(1),
              icon: const Icon(Icons.chat_bubble_rounded, size: 18),
              label: const Text('MindBot se baat karo'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    const stats = [
      ('50K+', 'Helped', AppTheme.saffron),
      ('4.9★', 'Rating', AppTheme.tealGlow),
      ('100%', 'Anonymous', AppTheme.indigoNeon),
      ('24/7', 'Available', AppTheme.saffronLight),
    ];
    return Row(
      children: stats.map((s) {
        return Expanded(
          child: GlassCard(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            borderColor: s.$3.withOpacity(0.2),
            child: Column(
              children: [
                Text(s.$1,
                    style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w800, fontSize: 16, color: s.$3)),
                Text(s.$2,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(fontSize: 10, color: Colors.white30)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHowItWorks(BuildContext context) {
    const steps = [
      ('1️⃣', 'Anonymous ho', 'Koi account nahi, zero data collection'),
      ('2️⃣', 'MindBot se baat karo', 'Hinglish mein, dil khol ke'),
      ('3️⃣', 'Mood track karo', 'Roz emoji se apna haal batao'),
      ('4️⃣', 'Help lelo', 'Helplines, breathing, quotes — sab yahan'),
    ];
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Kaise kaam karta hai?',
              style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 14),
          ...steps.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Text(s.$1, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.$2,
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white)),
                          Text(s.$3, style: GoogleFonts.nunito(fontSize: 12, color: Colors.white38)),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  void _showCrisisSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: AppTheme.errorRed.withOpacity(0.3)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const Text('🚨', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('Aap Safe Hain 💙',
                style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.errorRed)),
            const SizedBox(height: 8),
            Text('Abhi in mein se kisi ko call karo:',
                style: GoogleFonts.nunito(fontSize: 14, color: Colors.white38), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ...[
              ('iCall', '9152987821', '10am-8pm'),
              ('Vandrevala', '1860-2662-345', '24/7'),
              ('NIMHANS', '080-46110007', 'Mon-Sat'),
            ].map((h) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.glassBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.phone_rounded, color: AppTheme.successGreen, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(h.$1, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white)),
                            Text(h.$2, style: GoogleFonts.nunito(color: AppTheme.saffron, fontWeight: FontWeight.w700, fontSize: 13)),
                          ],
                        ),
                      ),
                      Text(h.$3, style: GoogleFonts.nunito(fontSize: 11, color: Colors.white30)),
                    ],
                  ),
                )),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Main theek hoon 🙏'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String icon, title, subtitle;
  final Color color;
  final int delay;
  final VoidCallback onTap;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.delay,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return NeonGlassCard(
      glowColor: color,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(icon, style: const TextStyle(fontSize: 34)),
          const SizedBox(height: 10),
          Text(title,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14, color: color)),
          const SizedBox(height: 2),
          Text(subtitle, style: GoogleFonts.nunito(fontSize: 12, color: Colors.white30)),
        ],
      ),
    ).animate(delay: Duration(milliseconds: delay)).fadeIn().slideY(begin: 0.2, end: 0, duration: 400.ms);
  }
}
