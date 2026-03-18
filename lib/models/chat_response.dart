class ChatResponse {
  final String message;
  final bool isCrisis;
  final List<String> quickReplies;

  ChatResponse({
    required this.message,
    this.isCrisis = false,
    this.quickReplies = const [],
  });
}
