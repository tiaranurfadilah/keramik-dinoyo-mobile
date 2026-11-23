import 'package:keramik_dinoyo_mobile/core/network/api_client.dart';
import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/data/models/dinoyo_ai_message.dart';

class DinoyoAiReply {
  const DinoyoAiReply({required this.reply, this.suggestions = const []});

  final String reply;
  final List<String> suggestions;
}

class DinoyoAiService {
  DinoyoAiService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instance;

  final ApiClient _apiClient;

  Future<DinoyoAiReply> sendMessage({
    required String message,
    required String conversationId,
    required List<DinoyoAiMessage> history,
  }) async {
    final response = await _apiClient.post(
      '/ai/chat',
      timeout: const Duration(seconds: 45),
      body: {
        'message': message,
        'conversation_id': conversationId,
        'history': [
          for (final item in history)
            {'role': item.role, 'content': item.content},
        ],
      },
    );

    if (response is! Map<String, dynamic> ||
        response['success'] != true ||
        response['data'] is! Map<String, dynamic>) {
      throw const ApiException('Format respons Dinoyo AI tidak valid.');
    }

    final data = response['data'] as Map<String, dynamic>;
    final reply = data['reply'];
    if (reply is! String || reply.trim().isEmpty) {
      throw const ApiException('Dinoyo AI tidak mengirim jawaban.');
    }

    final rawSuggestions = data['suggestions'];
    final suggestions = rawSuggestions is List
        ? rawSuggestions
            .whereType<String>()
            .map((suggestion) => suggestion.trim())
            .where((suggestion) => suggestion.isNotEmpty)
            .toList()
        : const <String>[];

    return DinoyoAiReply(reply: reply.trim(), suggestions: suggestions);
  }
}
