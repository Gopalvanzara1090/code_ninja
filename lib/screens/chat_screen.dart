import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/message.dart';
import '../utils/chatbot_engine.dart';
import '../theme/app_theme.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Message> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatbotEngine _engine = ChatbotEngine();
  bool _isTyping = false;
  List<String> _quickReplies = [
    'Exam tension hai',
    'Ghar waalon ka pressure',
    'Akela feel hota hoon',
    'Motivate karo',
  ];

  @override
  void initState() {
    super.initState();
    _loadHistory();
    Future.delayed(
        const Duration(milliseconds: 600),
        () => _addBotMessage(
              'Namaste! 🙏 Main MindBot hoon — aapka anonymous dost. Yahan judge nahi hoga, sirf samjha jayega. Kya chal raha hai?',
              [
                'Exam tension hai',
                'Placement ki chinta',
                'Akela feel hota hoon',
                'Bas baat karni hai'
              ],
            ));
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('chat_history');
    if (raw != null) {
      final List<dynamic> list = jsonDecode(raw);
      setState(() {
        _messages.insertAll(
            0,
            list
                .map((e) => Message.fromJson(e as Map<String, dynamic>))
                .toList());
      });
    }
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        'chat_history', jsonEncode(_messages.map((m) => m.toJson()).toList()));
  }

  void _addBotMessage(String text, List<String> qr) {
    setState(() {
      _messages
          .add(Message(text: text, isUser: false, timestamp: DateTime.now()));
      _quickReplies = qr;
      _isTyping = false;
    });
    _scrollToBottom();
    _saveHistory();
  }

  void _sendMessage(String text) async {
    if (text.trim().isEmpty) return;
    _controller.clear();
    setState(() {
      _messages.add(
          Message(text: text.trim(), isUser: true, timestamp: DateTime.now()));
      _isTyping = true;
      _quickReplies = [];
    });
    _scrollToBottom();
    _saveHistory();

    await Future.delayed(const Duration(milliseconds: 1200));
    final response = _engine.getResponse(text);

    if (response.isCrisis && mounted) _showCrisisDialog();
    if (mounted) _addBotMessage(response.message, response.quickReplies);
  }

  void _showCrisisDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: AppTheme.errorRed.withOpacity(0.4)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.white12,
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 20),
            const Text('🚨', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('Aap Safe Hain 💙',
                style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.errorRed)),
            const SizedBox(height: 8),
            Text('Please abhi call karo:',
                style: GoogleFonts.nunito(fontSize: 14, color: Colors.white38)),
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
                      const Icon(Icons.phone_rounded,
                          color: AppTheme.successGreen, size: 20),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(h.$1,
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: Colors.white)),
                            Text(h.$2,
                                style: GoogleFonts.nunito(
                                    color: AppTheme.saffron,
                                    fontWeight: FontWeight.w700)),
                          ])),
                      Text(h.$3,
                          style: GoogleFonts.nunito(
                              fontSize: 11, color: Colors.white30)),
                    ],
                  ),
                )),
            const SizedBox(height: 12),
            SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Main theek hoon 🙏'))),
          ],
        ),
      ),
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  void _clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('chat_history');
    setState(() => _messages.clear());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                    colors: [AppTheme.saffron, AppTheme.indigoNeon]),
                boxShadow:
                    AppTheme.neonShadow(AppTheme.saffron, blur: 10, spread: 1),
              ),
              child: const Center(
                  child: Text('🤖', style: TextStyle(fontSize: 20))),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('MindBot',
                  style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: Colors.white)),
              Row(children: [
                Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: AppTheme.successGreen)),
                const SizedBox(width: 5),
                Text('Online • Anonymous 🔒',
                    style: GoogleFonts.nunito(
                        fontSize: 11, color: AppTheme.successGreen)),
              ]),
            ]),
          ],
        ),
        actions: [
          IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: Colors.white38),
              onPressed: _clearHistory,
              tooltip: 'Clear chat'),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) return _TypingIndicator();
                final msg = _messages[index];
                return _ChatBubble(message: msg)
                    .animate()
                    .fadeIn(duration: 250.ms)
                    .slideY(begin: 0.15, end: 0);
              },
            ),
          ),
          // Quick replies
          if (_quickReplies.isNotEmpty)
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _quickReplies.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => _sendMessage(_quickReplies[i]),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: AppTheme.saffron.withOpacity(0.1),
                      border:
                          Border.all(color: AppTheme.saffron.withOpacity(0.3)),
                    ),
                    child: Text(_quickReplies[i],
                        style: GoogleFonts.nunito(
                            fontSize: 13,
                            color: AppTheme.saffronLight,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          // Input bar
          Container(
            margin: const EdgeInsets.fromLTRB(12, 0, 12, 90),
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            decoration: BoxDecoration(
              color: AppTheme.cardDark.withOpacity(0.8),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    maxLines: 3,
                    minLines: 1,
                    style:
                        GoogleFonts.nunito(color: Colors.white, fontSize: 14),
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: 'Kuch bhi likho — Hinglish mein...',
                      hintStyle: GoogleFonts.nunito(color: Colors.white24),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                    onSubmitted: _sendMessage,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _sendMessage(_controller.text),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                          colors: [AppTheme.saffron, AppTheme.indigoNeon]),
                      boxShadow: AppTheme.neonShadow(AppTheme.saffron,
                          blur: 12, spread: 1),
                    ),
                    child: const Icon(Icons.send_rounded,
                        color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final Message message;
  const _ChatBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                    colors: [AppTheme.saffron, AppTheme.indigoNeon]),
              ),
              child: const Center(
                  child: Text('🤖', style: TextStyle(fontSize: 14))),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: isUser
                    ? const LinearGradient(
                        colors: [AppTheme.indigo, AppTheme.indigoNeon])
                    : const LinearGradient(
                        colors: [AppTheme.cardDark2, AppTheme.cardDark]),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isUser ? 20 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 20),
                ),
                border: isUser ? null : Border.all(color: AppTheme.glassBorder),
                boxShadow: isUser
                    ? AppTheme.neonShadow(AppTheme.indigoNeon,
                        blur: 8, spread: 0)
                    : null,
              ),
              child: Text(
                message.text,
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  color: isUser ? Colors.white : Colors.white70,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      3,
      (i) => AnimationController(
          vsync: this, duration: const Duration(milliseconds: 500))
        ..repeat(reverse: true, period: Duration(milliseconds: 600 + i * 200)),
    );
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                  colors: [AppTheme.saffron, AppTheme.indigoNeon]),
            ),
            child:
                const Center(child: Text('🤖', style: TextStyle(fontSize: 14))),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.cardDark2,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomRight: Radius.circular(20),
                bottomLeft: Radius.circular(4),
              ),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                  3,
                  (i) => AnimatedBuilder(
                        animation: _controllers[i],
                        builder: (_, __) => Container(
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: 8,
                          height: 8 + _controllers[i].value * 6,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.saffron
                                .withOpacity(0.5 + _controllers[i].value * 0.5),
                            boxShadow: [
                              BoxShadow(
                                  color: AppTheme.saffron
                                      .withOpacity(_controllers[i].value * 0.4),
                                  blurRadius: 6)
                            ],
                          ),
                        ),
                      )),
            ),
          ),
        ],
      ),
    );
  }
}
