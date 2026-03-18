import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/breathing_particles.dart';

class ResourcesScreen extends StatefulWidget {
  const ResourcesScreen({super.key});

  @override
  State<ResourcesScreen> createState() => _ResourcesScreenState();
}

class _ResourcesScreenState extends State<ResourcesScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('Resources 📚', style: GoogleFonts.poppins(fontWeight: FontWeight.w800, color: Colors.white)),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelStyle: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 13),
          unselectedLabelStyle: GoogleFonts.nunito(fontWeight: FontWeight.w400, fontSize: 13),
          indicatorColor: AppTheme.saffron,
          indicatorSize: TabBarIndicatorSize.label,
          labelColor: AppTheme.saffron,
          unselectedLabelColor: Colors.white30,
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(text: '🚨 Helplines'),
            Tab(text: '🫁 Breathing'),
            Tab(text: '✨ Quotes'),
            Tab(text: '💡 Tips'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _HelplinesTab(),
          _BreathingTab(),
          _QuotesTab(),
          _TipsTab(),
        ],
      ),
    );
  }
}

// ─── Helplines ──────────────────────────────────────────────
class _HelplinesTab extends StatelessWidget {
  const _HelplinesTab();

  static const _lines = [
    (name: 'iCall', desc: 'Psychologists, Hindi available', number: '9152987821', hours: '10am–8pm', emoji: '📞'),
    (name: 'Vandrevala Foundation', desc: 'All India 24/7 free', number: '18602662345', hours: '24/7', emoji: '🏥'),
    (name: 'NIMHANS', desc: 'National Mental Health', number: '08046110007', hours: 'Mon–Sat', emoji: '🧠'),
    (name: 'Snehi', desc: 'Emotional support', number: '04424640050', hours: '8am–10pm', emoji: '🤝'),
    (name: 'Fortis Stress Helpline', desc: 'Emergency support', number: '08376804102', hours: '24/7', emoji: '🚑'),
  ];

  Future<void> _call(String number, BuildContext context) async {
    final uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Number: $number', style: GoogleFonts.nunito()), behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 100),
      children: [
        NeonGlassCard(
          glowColor: AppTheme.errorRed,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Text('🚨', style: TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(child: Text('Emergency mein 112 call karo. Yeh sab free aur confidential hain.',
                  style: GoogleFonts.nunito(fontSize: 13, color: Colors.white70))),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ..._lines.asMap().entries.map((e) {
          final h = e.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassCard(
              onTap: () => _call(h.number, context),
              child: Row(
                children: [
                  Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.saffron.withOpacity(0.15),
                    ),
                    child: Center(child: Text(h.emoji, style: const TextStyle(fontSize: 22))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(h.name, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white)),
                    Text(h.desc, style: GoogleFonts.nunito(color: Colors.white30, fontSize: 12)),
                    Row(children: [
                      Text(h.number, style: GoogleFonts.nunito(color: AppTheme.saffron, fontWeight: FontWeight.w700, fontSize: 13)),
                      const SizedBox(width: 8),
                      Text(h.hours, style: GoogleFonts.nunito(fontSize: 11, color: Colors.white24)),
                    ]),
                  ])),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.successGreen.withOpacity(0.15),
                    ),
                    child: const Icon(Icons.phone_rounded, color: AppTheme.successGreen, size: 18),
                  ),
                ],
              ),
            ).animate(delay: Duration(milliseconds: e.key * 80)).fadeIn().slideY(begin: 0.15, end: 0),
          );
        }),
      ],
    );
  }
}

// ─── Breathing ──────────────────────────────────────────────
class _BreathingTab extends StatefulWidget {
  const _BreathingTab();

  @override
  State<_BreathingTab> createState() => _BreathingTabState();
}

class _BreathingTabState extends State<_BreathingTab> {
  bool _running = false;
  String _label = 'Tap to Start 🫁';
  int _phase = 0;

  void _runCycle() async {
    if (!_running) return;
    setState(() { _label = 'Saans lo... 😮‍💨'; _phase = 1; });
    await Future.delayed(const Duration(seconds: 4));
    if (!_running || !mounted) return;
    setState(() { _label = 'Rok ke rakho... 🤐'; _phase = 2; });
    await Future.delayed(const Duration(seconds: 7));
    if (!_running || !mounted) return;
    setState(() { _label = 'Choddo... 💨'; _phase = 3; });
    await Future.delayed(const Duration(seconds: 8));
    if (!_running || !mounted) return;
    _runCycle();
  }

  void _toggle() {
    setState(() {
      _running = !_running;
      _label = _running ? 'Saans lo... 😮‍💨' : 'Tap to Start 🫁';
      _phase = _running ? 1 : 0;
    });
    if (_running) _runCycle();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).padding.bottom + 100),
      child: Column(
        children: [
          Text('4-7-8 Breathing', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 6),
          Text('Vagus nerve ko calm karta hai — science proven!',
              style: GoogleFonts.nunito(color: Colors.white30, fontSize: 13), textAlign: TextAlign.center),
          const SizedBox(height: 30),
          // Breathing particles
          GestureDetector(
            onTap: _toggle,
            child: SizedBox(
              width: 260,
              height: 260,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  BreathingParticles(isRunning: _running, phase: _phase),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_running ? '🫁' : '▶️', style: const TextStyle(fontSize: 42)),
                      const SizedBox(height: 8),
                      Text(_label, textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(_running ? 'Tap to stop' : 'Tap to start',
              style: GoogleFonts.nunito(color: Colors.white24, fontSize: 13)),
          const SizedBox(height: 30),
          // Phase cards
        const  Row(
            children: [
              _PhaseCard(num: '4', label: 'Saans lo', color: AppTheme.tealGlow),
              _PhaseCard(num: '7', label: 'Roko', color: AppTheme.indigoNeon),
              _PhaseCard(num: '8', label: 'Choddo', color: AppTheme.saffron),
            ],
          ),
          const SizedBox(height: 24),
          // 5-4-3-2-1 grounding
          GlassCard(
            child: ExpansionTile(
              title: Text('5-4-3-2-1 Grounding 🌍', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white)),
              iconColor: Colors.white30,
              collapsedIconColor: Colors.white30,
              childrenPadding: const EdgeInsets.only(bottom: 12),
              children: [
                ('5️⃣', '5 cheezein dekho'),
                ('4️⃣', '4 cheezein chhuo'),
                ('3️⃣', '3 sounds suno'),
                ('2️⃣', '2 smell karo'),
                ('1️⃣', '1 cheez taste karo'),
              ].map((s) => ListTile(
                dense: true,
                leading: Text(s.$1, style: const TextStyle(fontSize: 20)),
                title: Text(s.$2, style: GoogleFonts.nunito(fontSize: 14, color: Colors.white54)),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhaseCard extends StatelessWidget {
  final String num, label;
  final Color color;
  const _PhaseCard({required this.num, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(child: NeonGlassCard(
      glowColor: color,
      padding: const EdgeInsets.all(14),
      child: Column(children: [
        Text(num, style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w800, color: color)),
        Text('seconds', style: GoogleFonts.nunito(fontSize: 11, color: Colors.white24)),
        const SizedBox(height: 2),
        Text(label, textAlign: TextAlign.center, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white54)),
      ]),
    ));
  }
}

// ─── Quotes ─────────────────────────────────────────────────
class _QuotesTab extends StatefulWidget {
  const _QuotesTab();

  @override
  State<_QuotesTab> createState() => _QuotesTabState();
}

class _QuotesTabState extends State<_QuotesTab> {
  int _quoteIdx = 0;

  static const _quotes = [
    (text: 'सपने वो नहीं जो नींद में आते हैं, सपने वो हैं जो नींद उड़ा देते हैं।', author: '— Dr. APJ Abdul Kalam'),
    (text: 'उठो, जागो और तब तक मत रुको जब तक लक्ष्य प्राप्त न हो जाए।', author: '— Swami Vivekananda'),
    (text: 'खुद को बदलो — दुनिया बदल जाएगी।', author: '— Mahatma Gandhi'),
    (text: 'You are never too old to set another goal or to dream a new dream.', author: '— Dr. APJ Abdul Kalam'),
    (text: 'यह भी बीत जाएगा। हर तूफान के बाद शांति आती है।', author: '— Indian Wisdom'),
    (text: 'Failure is a stepping stone to success.', author: '— Dhirubhai Ambani'),
    (text: 'तुम काफी हो — ठीक इसी वक्त, ठीक इसी तरह।', author: '— MindfulIndia'),
    (text: 'Har raat ke baad subah aati hai. Tum bahut brave ho.', author: '— MindfulIndia'),
  ];

  void _next() => setState(() => _quoteIdx = (_quoteIdx + 1) % _quotes.length);
  void _prev() => setState(() => _quoteIdx = (_quoteIdx - 1 + _quotes.length) % _quotes.length);

  @override
  Widget build(BuildContext context) {
    final q = _quotes[_quoteIdx];
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('✨', style: TextStyle(fontSize: 50)),
          const SizedBox(height: 24),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: NeonGlassCard(
              key: ValueKey(_quoteIdx),
              glowColor: AppTheme.saffron,
              padding: const EdgeInsets.all(28),
              child: Column(
                children: [
                  Text('"${q.text}"', textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(fontSize: 18, fontStyle: FontStyle.italic, height: 1.6, fontWeight: FontWeight.w600, color: Colors.white)),
                  const SizedBox(height: 16),
                  Text(q.author, style: GoogleFonts.poppins(color: AppTheme.saffron, fontWeight: FontWeight.w700, fontSize: 14)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _prev,
                icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white38),
                style: IconButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.05)),
              ),
              const SizedBox(width: 16),
              Text('${_quoteIdx + 1} / ${_quotes.length}', style: GoogleFonts.nunito(color: Colors.white24)),
              const SizedBox(width: 16),
              IconButton(
                onPressed: _next,
                icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white38),
                style: IconButton.styleFrom(backgroundColor: Colors.white.withOpacity(0.05)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Tips ───────────────────────────────────────────────────
class _TipsTab extends StatelessWidget {
  const _TipsTab();

  static const _tips = [
    (emoji: '🍅', title: 'Pomodoro Technique', body: '25 min padho, 5 min break. Brain ke liye best!'),
    (emoji: '😴', title: 'Sleep Hygiene', body: 'Raat 10 baje phone band. 7-8 ghante zaroor lo.'),
    (emoji: '📓', title: 'Journaling', body: 'Roz 5 min — 3 grateful cheezein likho.'),
    (emoji: '📵', title: 'Social Media Detox', body: 'Subah 1 ghanta aur raat sone se pehle phone mat uthao.'),
    (emoji: '🏃', title: 'Exercise', body: 'Roz 20 min walk — free antidepressant hai!'),
    (emoji: '🤝', title: 'Social Connection', body: 'Ek trusted insaan se roz baat karo.'),
    (emoji: '💧', title: 'Hydration', body: 'Din mein 8-10 glass paani piyo.'),
    (emoji: '🌅', title: 'Morning Routine', body: 'Paani piyo, dhoop lo, ek kaam plan karo.'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).padding.bottom + 100),
      itemCount: _tips.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final tip = _tips[i];
        return GlassCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.saffron.withOpacity(0.12),
                ),
                child: Center(child: Text(tip.emoji, style: const TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tip.title, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 14, color: Colors.white)),
                const SizedBox(height: 2),
                Text(tip.body, style: GoogleFonts.nunito(fontSize: 13, height: 1.4, color: Colors.white38)),
              ])),
            ],
          ),
        ).animate(delay: Duration(milliseconds: i * 60)).fadeIn().slideY(begin: 0.12, end: 0);
      },
    );
  }
}
