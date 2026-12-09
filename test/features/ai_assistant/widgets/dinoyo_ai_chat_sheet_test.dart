import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/features/ai_assistant/data/models/dinoyo_ai_message.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/data/services/dinoyo_ai_service.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/viewmodels/dinoyo_ai_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/widgets/dinoyo_ai_chat_sheet.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';

class _MarkdownReplyService extends DinoyoAiService {
  @override
  Future<DinoyoAiReply> sendMessage({
    required String message,
    required String conversationId,
    required List<DinoyoAiMessage> history,
  }) async {
    return const DinoyoAiReply(
      reply: '**Keramik Josjis**\n\n'
          '**Alamat:** Jl. MT Haryono IX 9, Dinoyo, Jawa Timur\n\n'
          '1. WhatsApp: +62 812-3456-7890\n'
          '2. Buka setiap hari\n'
          '3. Tanya staf untuk rekomendasi produk',
    );
  }
}

void main() {
  testWidgets('renders AI replies as markdown and keeps user text plain', (
    tester,
  ) async {
    final viewModel = DinoyoAiViewModel(service: _MarkdownReplyService());
    final scrollController = ScrollController();
    await viewModel.send('**Rekomendasi toko**');

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ChangeNotifierProvider.value(
          value: viewModel,
          child: Scaffold(
            body: DinoyoAiChatSheet(scrollController: scrollController),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MarkdownBody), findsNWidgets(2));
    final renderedAiText = tester
        .widgetList<RichText>(
          find.descendant(
            of: find.byType(MarkdownBody),
            matching: find.byType(RichText),
          ),
        )
        .map((richText) => richText.text.toPlainText())
        .join();
    expect(renderedAiText, isNot(contains('**')));
    expect(find.text('**Rekomendasi toko**'), findsOneWidget);
    expect(find.textContaining('Keramik Josjis', findRichText: true),
        findsOneWidget);
    expect(find.textContaining('Jl. MT Haryono IX 9', findRichText: true),
        findsOneWidget);
    expect(find.textContaining('+62 812-3456-7890', findRichText: true),
        findsOneWidget);
    expect(
      find.textContaining('Tanya staf untuk rekomendasi produk',
          findRichText: true),
      findsOneWidget,
    );
    expect(scrollController.position.maxScrollExtent, greaterThan(0));
    expect(tester.takeException(), isNull);

    scrollController.dispose();
    viewModel.dispose();
  });
}
