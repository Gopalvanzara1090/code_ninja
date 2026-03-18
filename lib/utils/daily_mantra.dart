import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

/// Generates personalized daily mantra based on mood history.
class DailyMantra {
  static const _lowMoodMantras = [
    'तुम काफी हो। ठीक इसी वक्त, ठीक इसी तरह। 🌸',
    'यह भी बीत जाएगा — har andhere ke baad roshni aati hai। 💙',
    'Rona weakness nahi hai, himmat hai. Tu brave hai. 💪',
    'Ek bad day tumhari puri story nahi define karta. 🌅',
    'Chhoti cheezein matter karti hain — aaj ek cup chai enjoy karo. ☕',
    'Tum akele nahi ho — poori duniya mein koi na koi tumhare jaisa feel kar raha hai. 🤝',
    'APJ Kalam: "सपने वो नहीं जो नींद में आते हैं, सपने वो हैं जो नींद उड़ा देते हैं।" 🔥',
    'Tufaan ke baad hi indradhanush dikhta hai. 🌈',
  ];

  static const _midMoodMantras = [
    'Thoda aur push karo — tum sahi raaste pe ho! 🚀',
    'Har din ek nayi shuruaat hai. Aaj ka best de do. 🌟',
    'Consistency > Intensity. Roz thoda karo, bahut hoga. 📚',
    'Tumhari mehnat silent hai, par results loud honge. 🔊',
    'Gandhi ji: "खुद को बदलो — दुनिया बदल जाएगी।" ✨',
    'Neend achhi lo, paani piyo, ek walk maaro — basics matter. 💧',
    'Aaj ka mantra: "Main apna best de raha hoon, aur yeh kaafi hai." 🙏',
    'Comparison chhodo — tumhari race tumhari hai. 🏃',
  ];

  static const _highMoodMantras = [
    'Kya baat hai! Aaj energy level top pe hai! Aise hi chalo! 🔥',
    'Tumhari smile infectious hai — aaj kisi aur ko bhi happy karo! 😄',
    'Yeh positive vibe ko bottle karo — kal ke liye bhi kaam aayegi! 🎉',
    'Celebrate karo — tum deserve karte ho! 🥳',
    'Tumhari growth bahut inspiring hai. Keep going champion! 🏆',
    'Gratitude likhne ka din hai — 3 cheezein jo aaj achhi hain! ✍️',
    'Vivekananda: "उठो, जागो और तब तक मत रुको जब तक लक्ष्य न हो।" 🌅',
    'Aaj ka vibe: Unstoppable. Tum sab kar sakte ho! 💫',
  ];

  /// Returns a daily mantra personalized on recent mood scores.
  static Future<String> getMantra() async {
    final prefs = await SharedPreferences.getInstance();
    final rng = Random();

    // Check mood history for average
    final raw = prefs.getString('mood_history');
    double avgMood = 3.0; // neutral default
    if (raw != null) {
      try {
        final list = raw.split('"score":');
        if (list.length > 1) {
          final scores = <int>[];
          for (int i = 1; i < list.length && scores.length < 7; i++) {
            final numStr = list[i].split(',').first.split('}').first.trim();
            final n = int.tryParse(numStr);
            if (n != null && n > 0) scores.add(n);
          }
          if (scores.isNotEmpty) {
            avgMood = scores.reduce((a, b) => a + b) / scores.length;
          }
        }
      } catch (_) {}
    }

    // Pick mantra pool based on average mood
    List<String> pool;
    if (avgMood <= 2.0) {
      pool = _lowMoodMantras;
    } else if (avgMood <= 3.5) {
      pool = _midMoodMantras;
    } else {
      pool = _highMoodMantras;
    }

    // Use day-of-year for stable daily pick, with some randomness
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year)).inDays;
    return pool[(dayOfYear + rng.nextInt(3)) % pool.length];
  }
}
