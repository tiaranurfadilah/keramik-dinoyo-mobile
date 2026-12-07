import 'package:flutter/foundation.dart';

import 'package:keramik_dinoyo_mobile/features/ai_assistant/data/models/dinoyo_ai_message.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/data/services/dinoyo_ai_service.dart';

class DinoyoAiViewModel extends ChangeNotifier {
  DinoyoAiViewModel({DinoyoAiService? service})
      : _service = service ?? DinoyoAiService() {
    _startConversation();
  }

  static const welcomeMessage =
      'Halo! 👋 Mau cari tahu apa tentang pesona Keramik Dinoyo hari ini? Aku bisa bantu merekomendasikan studio, jadwal kelas memutar tanah liat, atau informasi produk unik!';

  static const popularQuestions = <String>[
    '🏺 Cari keramik',
    '🎨 Ada lokakarya apa?',
    '📍 Rekomendasi toko',
    '📖 Cerita Dinoyo',
    '⏰ Jam buka & rute',
  ];

  final DinoyoAiService _service;
  final List<DinoyoAiMessage> _messages = [];
  String _conversationId = '';
  bool _isSending = false;
  String? _error;
  List<String> _suggestions = const [];

  List<DinoyoAiMessage> get messages => List.unmodifiable(_messages);
  String get conversationId => _conversationId;
  bool get isSending => _isSending;
  String? get error => _error;
  List<String> get suggestions => _suggestions;
  bool get showPopularQuestions =>
      _messages.length == 1 && !_isSending && _error == null;

  void _startConversation() {
    _conversationId = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    _messages
      ..clear()
      ..add(
        DinoyoAiMessage(
          role: 'assistant',
          content: welcomeMessage,
          createdAt: DateTime.now(),
          isWelcome: true,
        ),
      );
    _suggestions = const [];
    _error = null;
  }

  void startNewConversation() {
    if (_isSending) return;
    _startConversation();
    notifyListeners();
  }

  List<DinoyoAiMessage> _recentHistory(Iterable<DinoyoAiMessage> source) {
    final history = source.where((item) => !item.isWelcome).toList();
    return history.length <= 8
        ? history
        : history.sublist(history.length - 8);
  }

  Future<bool> send(String text) async {
    final message = text.trim();
    if (message.isEmpty || _isSending) return false;

    final previousMessages = _recentHistory(_messages);
    _messages.add(
      DinoyoAiMessage(role: 'user', content: message, createdAt: DateTime.now()),
    );
    return _request(message, previousMessages);
  }

  Future<bool> retryLast() async {
    if (_isSending || _error == null) return false;
    final lastUserIndex = _messages.lastIndexWhere((item) => item.isUser);
    if (lastUserIndex < 0) return false;
    final message = _messages[lastUserIndex].content;
    final history = _recentHistory(_messages.take(lastUserIndex));
    return _request(message, history);
  }

  Future<bool> _request(
    String message,
    List<DinoyoAiMessage> history,
  ) async {
    _isSending = true;
    _error = null;
    _suggestions = const [];
    notifyListeners();
    try {
      final result = await _service.sendMessage(
        message: message,
        conversationId: _conversationId,
        history: history,
      );
      _messages.add(
        DinoyoAiMessage(
          role: 'assistant',
          content: result.reply,
          createdAt: DateTime.now(),
        ),
      );
      _suggestions = result.suggestions;
      return true;
    } catch (error) {
      _error = error.toString();
      return false;
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }
}
