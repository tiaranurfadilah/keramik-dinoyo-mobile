class DinoyoAiMessage {
  const DinoyoAiMessage({
    required this.role,
    required this.content,
    required this.createdAt,
    this.isWelcome = false,
  });

  final String role;
  final String content;
  final DateTime createdAt;
  final bool isWelcome;

  bool get isUser => role == 'user';
}
