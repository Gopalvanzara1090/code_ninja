import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  int _currentQ = 0;
  final List<int?> _answers = List.filled(10, null);
  bool _showResult = false;

  static const _questions = [
    'Pichle ek mahine mein, kitni baar aapko kisi unexpected cheez ne upset kiya?',
    'Kitni baar aapko important cheezein control karne mein mushkil hui?',
    'Kitni baar aap stressed ya nervous feel karte rahe?',
    'Kitni baar aap personal problems solve karne ke liye confident feel kiye?',
    'Kitni baar cheezein aapke according hoti gayi?',
    'Kitni baar aap un cheezein handle nahi kar paaye jo karni thi?',
    'Kitni baar aap events control karne mein successful rahe?',
    'Kitni baar aapne feel kiya ki cheezein bahut zyada ho gayi hain?',
    'Kitni baar aap cheezein manage karne mein confident rahe?',
    'Kitni baar aapko laga ki irritations control se bahar hain?',
  ];

  static const _options = ['Kabhi nahi', 'Bahut Kam', 'Kabhi Kabhi', 'Aksar', 'Bahut Zyada'];
  static const _reversed = {3, 4, 6, 8};

  int get _totalScore {
    int total = 0;
    for (int i = 0; i < _answers.length; i++) {
      final ans = _answers[i] ?? 0;
      total += _reversed.contains(i) ? (4 - ans) : ans;
    }
    return total;
  }

  String get _level {
    final s = _totalScore;
    if (s <= 13) return 'Low';
    if (s <= 26) return 'Moderate';
    return 'High';
  }

  Color get _levelColor {
    switch (_level) {
      case 'Low': return AppTheme.successGreen;
      case 'Moderate': return AppTheme.saffron;
      default: return AppTheme.errorRed;
    }
  }

  String get _levelEmoji => _level == 'Low' ? '🌸' : _level == 'Moderate' ? '🧘' : '🚨';

  List<String> get _recommendations {
    switch (_level) {
      case 'Low':
        return [
          '✅ Bahut achha! Stress well-managed hai.',
          '🧘 Regular meditation jaari rakho — 10 min roz.',
          '📚 Gratitude journaling try karo.',
          '😴 Neend 7-8 ghante maintain karo.',
        ];
      case 'Moderate':
        return [
          '⚠️ Thoda stress hai — manageable hai.',
          '🫁 Roz 4-7-8 breathing practice karo.',
          '📵 Social media screen time limit karo.',
          '🤝 Ek trusted dost se baat karo.',
          '🏃 Roz 20 min walk karo.',
        ];
      default:
        return [
          '🚨 High stress — please professional help lo.',
          '📞 iCall: 9152987821 (Hindi mein)',
          '🏫 College counselor se milao.',
          '🌙 Neend aur khana priority do.',
          '❤️ Khud pe harsh mat bano.',
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('Stress Assessment 🧠', style: GoogleFonts.poppins(fontWeight: FontWeight.w800, color: Colors.white)),
        actions: [
          if (_showResult)
            TextButton(
              onPressed: () => setState(() {
                _currentQ = 0;
                _answers.fillRange(0, 10, null);
                _showResult = false;
              }),
              child: Text('Dobara lo', style: GoogleFonts.nunito(color: AppTheme.saffron, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      body: _showResult ? _buildResult() : _buildQuestion(),
    );
  }

  Widget _buildQuestion() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.of(context).padding.bottom + 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress
          Row(
            children: [
              Text('Question ${_currentQ + 1} / ${_questions.length}',
                  style: GoogleFonts.nunito(color: Colors.white38, fontWeight: FontWeight.w600)),
              const Spacer(),
              Text('${((_currentQ / _questions.length) * 100).toInt()}%',
                  style: GoogleFonts.poppins(color: AppTheme.saffron, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          // Neon progress bar
          Container(
            height: 6,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(3),
              color: Colors.white.withOpacity(0.05),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: _currentQ / _questions.length,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  gradient: const LinearGradient(colors: [AppTheme.saffron, AppTheme.tealGlow]),
                  boxShadow: AppTheme.neonShadow(AppTheme.saffron, blur: 8, spread: 0),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Question dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_questions.length, (i) => Container(
              width: 8, height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i == _currentQ
                    ? AppTheme.saffron
                    : i < _currentQ
                        ? AppTheme.successGreen
                        : Colors.white.withOpacity(0.1),
                boxShadow: i == _currentQ ? AppTheme.neonShadow(AppTheme.saffron, blur: 8, spread: 0) : [],
              ),
            )),
          ),
          const SizedBox(height: 28),
          // Question card
          NeonGlassCard(
            glowColor: AppTheme.indigoNeon,
            padding: const EdgeInsets.all(22),
            child: Text(
              _questions[_currentQ],
              style: GoogleFonts.nunito(fontSize: 16, height: 1.6, fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ).animate().fadeIn(duration: 300.ms).slideX(begin: 0.1, end: 0),
          const SizedBox(height: 24),
          // Options
          ...List.generate(5, (i) {
            final selected = _answers[_currentQ] == i;
            return GestureDetector(
              onTap: () {
                setState(() => _answers[_currentQ] = i);
                Future.delayed(const Duration(milliseconds: 300), () {
                  if (_currentQ < _questions.length - 1) {
                    setState(() => _currentQ++);
                  } else {
                    setState(() => _showResult = true);
                  }
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: selected ? AppTheme.saffron.withOpacity(0.15) : Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? AppTheme.saffron : Colors.white.withOpacity(0.1),
                    width: selected ? 2 : 1,
                  ),
                  boxShadow: selected ? AppTheme.neonShadow(AppTheme.saffron, blur: 10, spread: 0) : [],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 20, height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: selected ? AppTheme.saffron : Colors.white24, width: 2),
                        color: selected ? AppTheme.saffron : Colors.transparent,
                      ),
                      child: selected ? const Icon(Icons.check, color: Colors.white, size: 14) : null,
                    ),
                    const SizedBox(width: 14),
                    Text(_options[i],
                        style: GoogleFonts.nunito(
                            fontSize: 15,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                            color: selected ? Colors.white : Colors.white54)),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildResult() {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 8, 24, MediaQuery.of(context).padding.bottom + 100),
      child: Column(
        children: [
          NeonGlassCard(
            glowColor: _levelColor,
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                Text(_levelEmoji, style: const TextStyle(fontSize: 64)).animate().scale(duration: 500.ms, curve: Curves.easeOut),
                const SizedBox(height: 16),
                Text('$_level Stress',
                    style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w800, color: _levelColor)),
                const SizedBox(height: 6),
                Text('Score: $_totalScore / 40', style: GoogleFonts.nunito(color: Colors.white38, fontSize: 16)),
                const SizedBox(height: 12),
                Text(
                  _level == 'Low'
                      ? 'Bahut achha! Stress well-managed hai. 🌸'
                      : _level == 'Moderate'
                          ? 'Thoda attention zaroori hai. Chhote steps help karenge! 🧘'
                          : 'High stress hai — please akele mat jhelo. Madad available hai! 💙',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(fontSize: 14, height: 1.5, color: Colors.white54),
                ),
              ],
            ),
          ).animate().fadeIn().slideY(begin: 0.2, end: 0),
          const SizedBox(height: 28),
          Align(alignment: Alignment.centerLeft,
              child: Text('Recommendations:', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white))),
          const SizedBox(height: 14),
          ..._recommendations.map((r) => GlassCard(
                padding: const EdgeInsets.all(14),
                child: Text(r, style: GoogleFonts.nunito(fontSize: 14, height: 1.5, color: Colors.white70)),
              )),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
