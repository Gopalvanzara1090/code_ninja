import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

/// Anonymous Community Wall — "Dil Ki Baat"
/// Users can post thoughts anonymously, see pre-seeded relatable posts, and ❤️ them.
class DilKiBaatScreen extends StatefulWidget {
  const DilKiBaatScreen({super.key});

  @override
  State<DilKiBaatScreen> createState() => _DilKiBaatScreenState();
}

class _DilKiBaatScreenState extends State<DilKiBaatScreen> {
  List<_Post> _posts = [];
  String _filter = 'All';
  final TextEditingController _postController = TextEditingController();
  String _selectedCategory = 'Academic';

  static const _categories = ['All', 'Academic', 'Family', 'Loneliness', 'Motivation', 'Love'];
  static const _categoryEmojis = {'Academic': '📚', 'Family': '🏠', 'Loneliness': '😔', 'Motivation': '💪', 'Love': '💕'};

  static const _preSeeded = [
    _Post(text: 'JEE ke baad jab result aaya toh papa ne kuch nahi bola. Wo silence bahut dard deti hai.', category: 'Academic', likes: 42, id: 'p1'),
    _Post(text: 'Hostel mein raat ko sab so jaate hain aur main ceiling dekh ke sochta rehta hoon — kya hoga mera?', category: 'Loneliness', likes: 67, id: 'p2'),
    _Post(text: 'Placement nahi hua. Ghar pe sab poochte hain "package kitna mila?". Kya jawab doon?', category: 'Academic', likes: 89, id: 'p3'),
    _Post(text: 'Mummy ka phone aaya — "beta khana kha liya?" Rona aa gaya. Itni si baat pe.', category: 'Family', likes: 124, id: 'p4'),
    _Post(text: 'Ek baar fail hone se zindagi khatam nahi hoti. Par wo feeling bahut real hoti hai.', category: 'Motivation', likes: 56, id: 'p5'),
    _Post(text: 'Sabke group mein main hoon par phir bhi akela. Ye wali loneliness sabse zyada dukhti hai.', category: 'Loneliness', likes: 93, id: 'p6'),
    _Post(text: 'Papa kehte hain engineering karo. Mujhe painting karni hai. Main galat hoon kya?', category: 'Family', likes: 71, id: 'p7'),
    _Post(text: 'Pehli baar counselor ke paas gaya. Best decision tha. Tum bhi jaao — koi judge nahi karega.', category: 'Motivation', likes: 108, id: 'p8'),
    _Post(text: 'College crush ko confess kiya aur gently reject ho gaya. Odd toh feel hota hai par zindagi chalti rahegi.', category: 'Love', likes: 45, id: 'p9'),
    _Post(text: 'Roz subah 5 baje uthta hoon padhai ke liye. Kabhi kabhi sochta hoon — kis liye? Phir yaad aata hai — apne liye.', category: 'Motivation', likes: 77, id: 'p10'),
    _Post(text: 'Breakup ke baad padhai mein mann nahi lagta. Koi nahi samajhta ki dard itna real hota hai.', category: 'Love', likes: 62, id: 'p11'),
    _Post(text: '3rd year mein 2 backlog hain. Duniya ko toh pata hai par mujhe kisi ne pucha nahi "tu theek hai?"', category: 'Academic', likes: 85, id: 'p12'),
    _Post(text: 'Aaj ek random stranger ne bus mein smile ki. Poore din achha laga. Chhoti cheezein matter karti hain.', category: 'Motivation', likes: 143, id: 'p13'),
    _Post(text: 'Ghar se 1000 km door hoon. Diwali pe akele hostel mein tha. Miss you Maa. 💙', category: 'Family', likes: 156, id: 'p14'),
    _Post(text: 'NEET 3rd attempt mein clear hua. Pehle 2 baar roya tha. Ab roya — par khushi se.', category: 'Academic', likes: 201, id: 'p15'),
  ];

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('dil_ki_baat_posts');
    if (raw != null) {
      final List<dynamic> list = jsonDecode(raw);
      setState(() => _posts = list.map((e) => _Post.fromJson(e as Map<String, dynamic>)).toList());
    } else {
      // First time — seed with pre-loaded posts
      setState(() => _posts = List.from(_preSeeded));
      _savePosts();
    }
  }

  Future<void> _savePosts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('dil_ki_baat_posts', jsonEncode(_posts.map((p) => p.toJson()).toList()));
  }

  void _addPost() {
    if (_postController.text.trim().isEmpty) return;
    final newPost = _Post(
      text: _postController.text.trim(),
      category: _selectedCategory,
      likes: 0,
      id: 'u${DateTime.now().millisecondsSinceEpoch}',
    );
    setState(() {
      _posts.insert(0, newPost);
      _postController.clear();
    });
    _savePosts();
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Aapki baat anonymously share ho gayi! 🫂', style: GoogleFonts.nunito(color: Colors.white)),
        backgroundColor: AppTheme.successGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _toggleLike(int index) {
    setState(() {
      _posts[index] = _posts[index].copyWith(
        likes: _posts[index].isLiked ? _posts[index].likes - 1 : _posts[index].likes + 1,
        isLiked: !_posts[index].isLiked,
      );
    });
    _savePosts();
  }

  List<_Post> get _filteredPosts =>
      _filter == 'All' ? _posts : _posts.where((p) => p.category == _filter).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dil Ki Baat 🫂', style: GoogleFonts.poppins(fontWeight: FontWeight.w800, fontSize: 18, color: Colors.white)),
            Text('Anonymous community wall', style: GoogleFonts.nunito(fontSize: 11, color: Colors.white30)),
          ],
        ),
      ),
      body: Column(
        children: [
          // Category filter
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final cat = _categories[i];
                final selected = _filter == cat;
                return GestureDetector(
                  onTap: () => setState(() => _filter = cat),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: selected ? AppTheme.saffron.withOpacity(0.15) : Colors.white.withOpacity(0.04),
                      border: Border.all(color: selected ? AppTheme.saffron : Colors.white.withOpacity(0.08)),
                    ),
                    child: Text(
                      cat == 'All' ? '🌐 All' : '${_categoryEmojis[cat]} $cat',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                        color: selected ? AppTheme.saffron : Colors.white38,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          // Posts
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).padding.bottom + 100),
              itemCount: _filteredPosts.length,
              itemBuilder: (context, i) {
                final post = _filteredPosts[i];
                return _PostCard(
                  post: post,
                  onLike: () {
                    final idx = _posts.indexOf(post);
                    if (idx >= 0) _toggleLike(idx);
                  },
                ).animate(delay: Duration(milliseconds: i.clamp(0, 10) * 60)).fadeIn().slideY(begin: 0.1, end: 0);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: Container(
        margin: const EdgeInsets.only(bottom: 80),
        child: FloatingActionButton.extended(
          onPressed: () => _showNewPostSheet(context),
          backgroundColor: AppTheme.saffron,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.edit_rounded),
          label: Text('Apni Baat Likho', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }

  void _showNewPostSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.cardDark,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: AppTheme.glassBorder),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Text('Dil Ki Baat Likho ✍️', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 6),
              Text('100% anonymous — koi nahi janega ye aapne likha hai', style: GoogleFonts.nunito(fontSize: 12, color: Colors.white30)),
              const SizedBox(height: 16),
              // Category selector
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: _categories.where((c) => c != 'All').map((cat) {
                    final selected = _selectedCategory == cat;
                    return GestureDetector(
                      onTap: () => setState(() { _selectedCategory = cat; Navigator.pop(context); _showNewPostSheet(context); }),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: selected ? AppTheme.saffron.withOpacity(0.15) : Colors.white.withOpacity(0.05),
                          border: Border.all(color: selected ? AppTheme.saffron : Colors.white12),
                        ),
                        child: Text('${_categoryEmojis[cat]} $cat',
                            style: GoogleFonts.nunito(fontSize: 12, color: selected ? AppTheme.saffron : Colors.white38, fontWeight: selected ? FontWeight.w700 : FontWeight.w400)),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _postController,
                maxLines: 4,
                maxLength: 280,
                style: GoogleFonts.nunito(color: Colors.white, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Jo feel ho raha hai wo likho... completely anonymous hai.',
                  hintStyle: GoogleFonts.nunito(color: Colors.white24),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.05),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  counterStyle: GoogleFonts.nunito(color: Colors.white24),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _addPost,
                  child: Text('Anonymous Post Karo 🫂', style: GoogleFonts.poppins(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Post {
  final String text, category, id;
  final int likes;
  final bool isLiked;

  const _Post({required this.text, required this.category, required this.likes, required this.id, this.isLiked = false});

  _Post copyWith({int? likes, bool? isLiked}) => _Post(text: text, category: category, id: id, likes: likes ?? this.likes, isLiked: isLiked ?? this.isLiked);

  Map<String, dynamic> toJson() => {'text': text, 'category': category, 'id': id, 'likes': likes, 'isLiked': isLiked};

  factory _Post.fromJson(Map<String, dynamic> json) => _Post(
    text: json['text'] as String,
    category: json['category'] as String,
    id: json['id'] as String,
    likes: json['likes'] as int,
    isLiked: json['isLiked'] as bool? ?? false,
  );
}

class _PostCard extends StatelessWidget {
  final _Post post;
  final VoidCallback onLike;
  const _PostCard({required this.post, required this.onLike});

  static const _avatars = ['🌸', '🌊', '🔥', '🌿', '⭐', '🦋', '🌙', '💫', '🎭', '🎪'];
  static const _names = ['Anonymous Lotus', 'Silent Wave', 'Brave Flame', 'Green Soul', 'Night Star',
    'Free Butterfly', 'Moon Child', 'Cosmic Mind', 'Hidden Face', 'Circus Heart'];
  static const _categoryEmojis = {'Academic': '📚', 'Family': '🏠', 'Loneliness': '😔', 'Motivation': '💪', 'Love': '💕'};

  @override
  Widget build(BuildContext context) {
    final hash = post.id.hashCode.abs() % _avatars.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 34, height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.saffron.withOpacity(0.12),
                  ),
                  child: Center(child: Text(_avatars[hash], style: const TextStyle(fontSize: 18))),
                ),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_names[hash], style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12, color: Colors.white54)),
                  Text('${_categoryEmojis[post.category] ?? ''} ${post.category}',
                      style: GoogleFonts.nunito(fontSize: 10, color: Colors.white24)),
                ])),
              ],
            ),
            const SizedBox(height: 12),
            // Content
            Text(post.text, style: GoogleFonts.nunito(fontSize: 14.5, height: 1.5, color: Colors.white70)),
            const SizedBox(height: 12),
            // Like button
            Row(
              children: [
                GestureDetector(
                  onTap: onLike,
                  child: Row(
                    children: [
                      Icon(
                        post.isLiked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                        color: post.isLiked ? Colors.redAccent : Colors.white24,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text('${post.likes}', style: GoogleFonts.nunito(
                          fontSize: 13,
                          color: post.isLiked ? Colors.redAccent : Colors.white24,
                          fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(Icons.lock_outline_rounded, color: Colors.white12, size: 14),
                const SizedBox(width: 4),
                Text('Anonymous', style: GoogleFonts.nunito(fontSize: 10, color: Colors.white12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
