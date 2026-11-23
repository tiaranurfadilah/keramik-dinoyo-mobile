import 'package:flutter_test/flutter_test.dart';

import 'package:keramik_dinoyo_mobile/features/ai_assistant/data/models/dinoyo_ai_message.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/data/services/dinoyo_ai_service.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/viewmodels/dinoyo_ai_viewmodel.dart';

class _FakeDinoyoAiService extends DinoyoAiService {
  _FakeDinoyoAiService({this.shouldFail = false});

  bool shouldFail;
  final sentMessages = <String>[];
  final sentHistory = <List<DinoyoAiMessage>>[];

  @override
  Future<DinoyoAiReply> sendMessage({
    required String message,
    required String conversationId,
    required List<DinoyoAiMessage> history,
  }) async {
    sentMessages.add(message);
    sentHistory.add(history);
    if (shouldFail) throw Exception('Backend tidak tersedia.');
    return const DinoyoAiReply(
      reply: 'Jawaban dari layanan AI.',
      suggestions: ['Tanya tentang workshop'],
    );
  }
}

void main() {
  test('starts with welcome and sends a question to the AI service', () async {
    final service = _FakeDinoyoAiService();
    final viewModel = DinoyoAiViewModel(service: service);

    expect(viewModel.messages.single.content, DinoyoAiViewModel.welcomeMessage);
    expect(viewModel.showPopularQuestions, isTrue);

    final sent = await viewModel.send('🏺 Cari keramik');

    expect(sent, isTrue);
    expect(service.sentMessages, ['🏺 Cari keramik']);
    expect(service.sentHistory.single, isEmpty);
    expect(viewModel.messages.map((message) => message.role), [
      'assistant',
      'user',
      'assistant',
    ]);
    expect(viewModel.messages.last.content, 'Jawaban dari layanan AI.');
    expect(viewModel.suggestions, ['Tanya tentang workshop']);
  });

  test('keeps failed question available for retry and resets new conversation', () async {
    final service = _FakeDinoyoAiService(shouldFail: true);
    final viewModel = DinoyoAiViewModel(service: service);
    final firstConversationId = viewModel.conversationId;

    expect(await viewModel.send('Rekomendasi toko'), isFalse);
    expect(viewModel.error, contains('Backend tidak tersedia.'));
    expect(await viewModel.retryLast(), isFalse);
    expect(service.sentMessages, ['Rekomendasi toko', 'Rekomendasi toko']);

    viewModel.startNewConversation();

    expect(viewModel.conversationId, isNot(firstConversationId));
    expect(viewModel.messages.single.isWelcome, isTrue);
    expect(viewModel.error, isNull);
  });
}
