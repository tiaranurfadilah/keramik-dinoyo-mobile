import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:keramik_dinoyo_mobile/core/network/api_client.dart';
import 'package:keramik_dinoyo_mobile/core/network/api_exception.dart';
import 'package:keramik_dinoyo_mobile/core/storage/token_storage.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/data/models/dinoyo_ai_message.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/data/services/dinoyo_ai_service.dart';

class _MemoryTokenStore implements TokenStore {
  @override
  Future<String?> read() async => 'test-token';

  @override
  Future<void> write(String token) async {}

  @override
  Future<void> delete() async {}
}

void main() {
  test('sends chat context through authenticated API and parses reply', () async {
    final apiClient = ApiClient(
      baseUrl: 'http://localhost:5050/api',
      tokenStorage: _MemoryTokenStore(),
      client: MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/ai/chat');
        expect(request.headers['Authorization'], 'Bearer test-token');
        expect(jsonDecode(request.body), {
          'message': 'Ada workshop apa?',
          'conversation_id': 'conversation-1',
          'history': [
            {'role': 'user', 'content': 'Cari studio'},
            {'role': 'assistant', 'content': 'Studio tersedia di Dinoyo.'},
          ],
        });
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'conversation_id': 'conversation-1',
              'reply': 'Ada workshop yang tersedia.',
              'suggestions': ['Lihat jadwal workshop'],
            },
          }),
          200,
        );
      }),
    );

    final service = DinoyoAiService(apiClient: apiClient);
    final result = await service.sendMessage(
      message: 'Ada workshop apa?',
      conversationId: 'conversation-1',
      history: [
        DinoyoAiMessage(
          role: 'user',
          content: 'Cari studio',
          createdAt: DateTime.utc(2026, 1, 1),
        ),
        DinoyoAiMessage(
          role: 'assistant',
          content: 'Studio tersedia di Dinoyo.',
          createdAt: DateTime.utc(2026, 1, 1),
        ),
      ],
    );

    expect(result.reply, 'Ada workshop yang tersedia.');
    expect(result.suggestions, ['Lihat jadwal workshop']);
  });

  test('rejects an invalid backend response format', () async {
    final apiClient = ApiClient(
      baseUrl: 'http://localhost:5050/api',
      tokenStorage: _MemoryTokenStore(),
      client: MockClient(
        (_) async => http.Response('{"success":true,"data":{}}', 200),
      ),
    );

    await expectLater(
      DinoyoAiService(apiClient: apiClient).sendMessage(
        message: 'Cari keramik',
        conversationId: 'conversation-2',
        history: const [],
      ),
      throwsA(isA<ApiException>()),
    );
  });
}
