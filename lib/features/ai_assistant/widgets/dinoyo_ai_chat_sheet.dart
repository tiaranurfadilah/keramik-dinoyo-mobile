import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:provider/provider.dart';

import 'package:keramik_dinoyo_mobile/features/ai_assistant/data/models/dinoyo_ai_message.dart';
import 'package:keramik_dinoyo_mobile/features/ai_assistant/viewmodels/dinoyo_ai_viewmodel.dart';
import 'package:keramik_dinoyo_mobile/shared/theme/app_theme.dart';

class DinoyoAiChatSheet extends StatefulWidget {
  const DinoyoAiChatSheet({super.key, required this.scrollController});

  final ScrollController scrollController;

  @override
  State<DinoyoAiChatSheet> createState() => _DinoyoAiChatSheetState();
}

class _DinoyoAiChatSheetState extends State<DinoyoAiChatSheet> {
  late DinoyoAiViewModel _viewModel;
  bool _hasViewModel = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasViewModel) return;
    _viewModel = context.read<DinoyoAiViewModel>();
    _viewModel.addListener(_scrollToLatest);
    _hasViewModel = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToLatest());
  }

  @override
  void dispose() {
    if (_hasViewModel) _viewModel.removeListener(_scrollToLatest);
    super.dispose();
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.scrollController.hasClients) return;
      final position = widget.scrollController.position;
      widget.scrollController.animateTo(
        position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DinoyoAiViewModel>();

    return Material(
      color: AppColors.background,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            _buildHeader(context, vm),
            const Divider(height: 1, color: AppColors.border),
            Expanded(child: _buildMessages(context, vm)),
            _MessageComposer(
              key: ValueKey(vm.conversationId),
              isSending: vm.isSending,
              onSend: vm.send,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, DinoyoAiViewModel vm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 13, 10, 13),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.peach,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.auto_awesome,
              size: 23,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Dinoyo AI',
                      style: AppText.sans(size: 17, weight: FontWeight.w800),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sage,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'KRIYA BOT',
                        style: AppText.sans(
                          size: 8,
                          weight: FontWeight.w800,
                          color: AppColors.sageDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Temanmu menjelajahi Kampung Keramik',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.sans(size: 11, color: AppColors.brown),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Percakapan baru',
            onPressed: vm.isSending ? null : vm.startNewConversation,
            icon: const Icon(Icons.refresh_rounded),
            color: AppColors.brown,
          ),
          IconButton(
            tooltip: 'Tutup percakapan',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
            color: AppColors.brown,
          ),
        ],
      ),
    );
  }

  Widget _buildMessages(BuildContext context, DinoyoAiViewModel vm) {
    return ListView(
      controller: widget.scrollController,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      children: [
        for (final message in vm.messages) _MessageBubble(message: message),
        if (vm.showPopularQuestions) _buildPopularQuestions(vm),
        if (vm.isSending) const _TypingBubble(),
        if (vm.error != null) _buildError(vm),
        if (vm.suggestions.isNotEmpty) _buildSuggestions(vm),
      ],
    );
  }

  Widget _buildPopularQuestions(DinoyoAiViewModel vm) {
    return Padding(
      padding: const EdgeInsets.only(left: 38, top: 5, bottom: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final question in DinoyoAiViewModel.popularQuestions)
            _QuestionChip(
              label: question,
              onTap: vm.isSending ? null : () => vm.send(question),
            ),
        ],
      ),
    );
  }

  Widget _buildSuggestions(DinoyoAiViewModel vm) {
    return Padding(
      padding: const EdgeInsets.only(left: 38, top: 0, bottom: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final suggestion in vm.suggestions)
            _QuestionChip(
              label: suggestion,
              onTap: vm.isSending ? null : () => vm.send(suggestion),
            ),
        ],
      ),
    );
  }

  Widget _buildError(DinoyoAiViewModel vm) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(38, 2, 12, 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE8DF),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.primary, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                vm.error!,
                style: AppText.sans(size: 12, color: AppColors.brown),
              ),
            ),
            TextButton(
              onPressed: vm.isSending ? null : vm.retryLast,
              child: Text(
                'Coba lagi',
                style: AppText.sans(
                  size: 12,
                  weight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final DinoyoAiMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final timestamp = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(message.createdAt),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            const _AiAvatar(),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: isUser ? AppColors.primary : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isUser ? 18 : 5),
                      bottomRight: Radius.circular(isUser ? 5 : 18),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x10000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: isUser
                      ? Text(
                          message.content,
                          style: AppText.sans(
                            size: 13,
                            color: Colors.white,
                            height: 1.4,
                          ),
                        )
                      : MarkdownBody(
                          data: message.content,
                          styleSheet:
                              MarkdownStyleSheet.fromTheme(Theme.of(context))
                                  .copyWith(
                            p: AppText.sans(
                              size: 13,
                              color: AppColors.ink,
                              height: 1.4,
                            ),
                            listBullet: AppText.sans(
                              size: 13,
                              color: AppColors.ink,
                              height: 1.4,
                            ),
                            strong: AppText.sans(
                              size: 13,
                              weight: FontWeight.w700,
                              color: AppColors.ink,
                              height: 1.4,
                            ),
                            em: AppText.sans(
                              size: 13,
                              color: AppColors.ink,
                              height: 1.4,
                              style: FontStyle.italic,
                            ),
                            pPadding: EdgeInsets.zero,
                            blockSpacing: 4,
                          ),
                        ),
                ),
                const SizedBox(height: 4),
                Text(
                  timestamp,
                  style: AppText.sans(size: 9, color: AppColors.muted),
                ),
              ],
            ),
          ),
          if (isUser) const SizedBox(width: 36),
        ],
      ),
    );
  }
}

class _AiAvatar extends StatelessWidget {
  const _AiAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: const BoxDecoration(
        color: AppColors.peach,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.auto_awesome, size: 16, color: AppColors.primary),
    );
  }
}

class _QuestionChip extends StatelessWidget {
  const _QuestionChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      label: Text(label),
      labelStyle: AppText.sans(
        size: 11,
        weight: FontWeight.w600,
        color: AppColors.brown,
      ),
      backgroundColor: const Color(0xFFFFFBF7),
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _AiAvatar(),
          SizedBox(width: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(width: 8),
                  Text('Dinoyo AI sedang berpikir...'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageComposer extends StatefulWidget {
  const _MessageComposer({
    super.key,
    required this.isSending,
    required this.onSend,
  });

  final bool isSending;
  final Future<bool> Function(String message) onSend;

  @override
  State<_MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<_MessageComposer> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text;
    if (text.trim().isEmpty || widget.isSending) return;
    final sent = await widget.onSend(text);
    if (sent && mounted) {
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSend = _controller.text.trim().isNotEmpty && !widget.isSending;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        14,
        10,
        14,
        10,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Tulis pertanyaanmu...',
                hintStyle: AppText.sans(size: 13, color: AppColors.muted),
                filled: true,
                fillColor: AppColors.field,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          SizedBox(
            width: 44,
            height: 44,
            child: IconButton.filled(
              tooltip: 'Kirim pesan',
              onPressed: canSend ? _send : null,
              style: IconButton.styleFrom(
                backgroundColor: canSend ? AppColors.primary : AppColors.border,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.send_rounded, size: 19),
            ),
          ),
        ],
      ),
    );
  }
}
