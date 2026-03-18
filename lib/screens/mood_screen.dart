import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/mood_entry.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import 'package:intl/intl.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  final List<MoodEntry> _entries = [];
  int? _selectedMood;
  final TextEditingController _noteController = TextEditingController();
  bool _savedToday = false;

  static const _emojis = ['😔', '😟', '😐', '🙂', '😄'];
  static const _labels = ['Bahut Udaas', 'Thoda Low', 'Theek Hoon', 'Achha', 'Bahut Khush'];
  static const _colors = [
    Color(0xFFE53935), Color(0xFFFF7043), Color(0xFFFFA726),
    Color(0xFF66BB6A), Color(0xFF26C6DA),
  ];

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('mood_history');
    if (raw != null) {
      final List<dynamic> list = jsonDecode(raw);
      setState(() {
        _entries.addAll(list.map((e) => MoodEntry.fromJson(e as Map<String, dynamic>)));
      });
      final today = DateTime.now();
      _savedToday = _entries.any((e) =>
          e.date.year == today.year && e.date.month == today.month && e.date.day == today.day);
    }
  }

  Future<void> _saveEntry() async {
    if (_selectedMood == null) return;
    final entry = MoodEntry(date: DateTime.now(), score: _selectedMood! + 1, note: _noteController.text.trim());
    setState(() {
      _entries.add(entry);
      _savedToday = true;
      _selectedMood = null;
      _noteController.clear();
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mood_history', jsonEncode(_entries.map((e) => e.toJson()).toList()));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Mood save ho gaya! 🎉', style: GoogleFonts.nunito(color: Colors.white)),
          backgroundColor: AppTheme.successGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  List<MoodEntry> get _last7Days {
    final now = DateTime.now();
    final result = <MoodEntry>[];
    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day - i);
      final entry = _entries.lastWhere(
        (e) => e.date.year == day.year && e.date.month == day.month && e.date.day == day.day,
        orElse: () => MoodEntry(date: day, score: 0),
      );
      result.add(entry);
    }
    return result;
  }

  int get _streak {
    if (_entries.isEmpty) return 0;
    int streak = 0;
    final now = DateTime.now();
    for (int i = 0; i <= 365; i++) {
      final day = DateTime(now.year, now.month, now.day - i);
      final found = _entries.any((e) => e.date.year == day.year && e.date.month == day.month && e.date.day == day.day);
      if (found) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  @override
  Widget build(BuildContext context) {
    final days = _last7Days;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('Mood Tracker 😊', style: GoogleFonts.poppins(fontWeight: FontWeight.w800, color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 8, 20, MediaQuery.of(context).padding.bottom + 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Streak badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppTheme.saffron, Color(0xFFFF6B35)]),
                borderRadius: BorderRadius.circular(30),
                boxShadow: AppTheme.neonShadow(AppTheme.saffron, blur: 15, spread: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🔥', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Text('$_streak din ka streak!',
                      style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                ],
              ),
            ).animate().fadeIn().slideX(begin: -0.2, end: 0),
            const SizedBox(height: 24),

            // 7-day chart
            Text('Pichhle 7 din', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
            const SizedBox(height: 14),
            GlassCard(
              child: SizedBox(
                height: 180,
                child: LineChart(
                  LineChartData(
                    minY: 0, maxY: 6,
                    gridData: FlGridData(show: true, drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) => FlLine(color: Colors.white.withOpacity(0.06), strokeWidth: 1)),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: true, reservedSize: 24,
                          getTitlesWidget: (value, meta) {
                            final dayName = DateFormat('E').format(days[value.toInt()].date);
                            return Text(dayName, style: GoogleFonts.nunito(fontSize: 11, color: Colors.white30));
                          },
                        ),
                      ),
                    ),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: List.generate(7, (i) => FlSpot(i.toDouble(), days[i].score.toDouble())),
                        isCurved: true, curveSmoothness: 0.4,
                        gradient: const LinearGradient(colors: [AppTheme.saffron, AppTheme.tealGlow]),
                        barWidth: 3,
                        belowBarData: BarAreaData(show: true,
                          gradient: LinearGradient(
                            colors: [AppTheme.saffron.withOpacity(0.2), AppTheme.saffron.withOpacity(0)],
                            begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          ),
                        ),
                        dotData: FlDotData(show: true,
                          getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                            radius: 5, color: AppTheme.saffron, strokeWidth: 2, strokeColor: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // Mood picker
            if (!_savedToday) ...[
              Text('Aaj ka mood?', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(5, (i) {
                  final selected = _selectedMood == i;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedMood = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? _colors[i].withOpacity(0.2) : Colors.transparent,
                        border: Border.all(color: selected ? _colors[i] : Colors.transparent, width: 2),
                        boxShadow: selected ? AppTheme.neonShadow(_colors[i], blur: 15, spread: 1) : [],
                      ),
                      child: Column(
                        children: [
                          Text(_emojis[i], style: TextStyle(fontSize: selected ? 38 : 28)),
                          if (selected)
                            Text(_labels[i],
                                style: GoogleFonts.nunito(fontSize: 10, color: _colors[i], fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              GlassCard(
                padding: EdgeInsets.zero,
                child: TextField(
                  controller: _noteController,
                  maxLines: 2,
                  style: GoogleFonts.nunito(color: Colors.white70),
                  decoration: InputDecoration(
                    hintText: 'Kuch note karna chahte ho? (optional)',
                    hintStyle: GoogleFonts.nunito(color: Colors.white24),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.all(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _selectedMood != null ? _saveEntry : null,
                  child: const Text('Mood Save Karo 💾'),
                ),
              ),
            ] else
              NeonGlassCard(
                glowColor: AppTheme.successGreen,
                child: Row(
                  children: [
                    const Text('✅', style: TextStyle(fontSize: 28)),
                    const SizedBox(width: 12),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Aaj ka mood save ho gaya!', style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white)),
                      Text('Kal wapas aana 🌅', style: GoogleFonts.nunito(color: Colors.white38)),
                    ]),
                  ],
                ),
              ),
            const SizedBox(height: 28),

            // History
            if (_entries.isNotEmpty) ...[
              Text('Purani entries', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 12),
              ..._entries.reversed.take(10).map((e) => GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Text(e.score > 0 ? _emojis[e.score - 1] : '—', style: const TextStyle(fontSize: 24)),
                        const SizedBox(width: 12),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(DateFormat('d MMM yyyy').format(e.date),
                              style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white)),
                          if (e.note.isNotEmpty) Text(e.note, style: GoogleFonts.nunito(fontSize: 12, color: Colors.white38)),
                        ]),
                      ],
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }
}
