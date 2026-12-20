import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/gemini_chat_service.dart';
import '../../domain/chat_message.dart';
import '../providers/ai_providers.dart';

class AiChatPage extends ConsumerStatefulWidget {
  const AiChatPage({super.key});

  @override
  ConsumerState<AiChatPage> createState() => _AiChatPageState();
}

class _AiChatPageState extends ConsumerState<AiChatPage> {
  final _inputController = TextEditingController();
  final _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];

  bool _isGenerating = false;
  ValueNotifier<String>? _streamingText;
  int? _streamingMessageIndex;
  Timer? _scrollTimer;
  String? _lastError;
  String? _retryPrompt;
  int? _retryMessageIndex;

  @override
  void dispose() {
    _scrollTimer?.cancel();
    _streamingText?.dispose();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send({String? prompt, bool retry = false}) async {
    final question = (prompt ?? _inputController.text).trim();
    if (question.isEmpty || _isGenerating) return;

    late final int answerIndex;
    late final ValueNotifier<String> streamingText;
    setState(() {
      _lastError = null;
      if (retry && _retryMessageIndex != null) {
        answerIndex = _retryMessageIndex!;
        _messages[answerIndex] = const ChatMessage(
          role: ChatMessageRole.assistant,
          text: '',
        );
      } else {
        _inputController.clear();
        _messages.add(ChatMessage(role: ChatMessageRole.user, text: question));
        answerIndex = _messages.length;
        _messages.add(
          const ChatMessage(role: ChatMessageRole.assistant, text: ''),
        );
        _retryPrompt = question;
        _retryMessageIndex = answerIndex;
      }
      streamingText = ValueNotifier('');
      _streamingText = streamingText;
      _streamingMessageIndex = answerIndex;
      _isGenerating = true;
    });
    _scheduleScrollToBottom();

    String? responseText;
    String? errorMessage;
    try {
      await for (final chunk
          in ref
              .read(geminiChatServiceProvider)
              .reply(question, bypassCache: retry)) {
        if (!mounted) return;
        streamingText.value = '${streamingText.value}$chunk';
        _scheduleScrollToBottom();
      }
    } catch (error) {
      if (!mounted) return;
      final cached = ref.read(aiUsageStoreProvider).cachedReply(question);
      errorMessage = error is AiChatException ? error.message : 'Tidak dapat menghubungi layanan AI. Periksa koneksi lalu coba lagi.';
      responseText = cached == null
          ? errorMessage
          : '$cached\n\nJawaban dari cache lokal karena layanan AI gagal.';
    } finally {
      if (mounted) {
        final notifier = _streamingText;
        setState(() {
          if (errorMessage != null) _lastError = errorMessage;
          _messages[answerIndex] = _messages[answerIndex].copyWith(
            text: responseText ?? streamingText.value,
          );
          _streamingText = null;
          _streamingMessageIndex = null;
          _isGenerating = false;
        });
        if (notifier != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            notifier.dispose();
          });
        }
        _scheduleScrollToBottom();
      }
    }
  }

  void _scheduleScrollToBottom() {
    if (_scrollTimer?.isActive ?? false) return;
    _scrollTimer = Timer(const Duration(milliseconds: 120), () {
      _scrollTimer = null;
      if (!mounted || !_scrollController.hasClients) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final apiKeyConfigured = ref.watch(aiApiKeyConfiguredProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Chat AI')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Column(
              children: [
                Card(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.privacy_tip_outlined),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Pesan dikirim ke Google Gemini. Jangan kirim '
                            'NIM, kata sandi, atau informasi pribadi/sensitif.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                apiKeyConfigured.when(
                  data: (configured) => configured
                      ? const SizedBox.shrink()
                      : Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => context.go('/settings'),
                            icon: const Icon(Icons.key),
                            label: const Text('Atur Gemini API key'),
                          ),
                        ),
                  loading: () => const LinearProgressIndicator(),
                  error: (error, _) => Text(
                    'Status API key tidak dapat dibaca: $error',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _messages.isEmpty
                ? const _EmptyChat()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) => _ChatBubble(
                      message: _messages[index],
                      streamingText: index == _streamingMessageIndex
                          ? _streamingText
                          : null,
                      isLoading:
                          _isGenerating &&
                          index == _streamingMessageIndex &&
                          (_streamingText?.value.isEmpty ?? false),
                    ),
                  ),
          ),
          if (_lastError != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _lastError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _isGenerating || _retryPrompt == null
                        ? null
                        : () => _send(prompt: _retryPrompt, retry: true),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba lagi'),
                  ),
                ],
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: GeminiChatService.maxPromptLength,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.newline,
                      decoration: const InputDecoration(
                        hintText: 'Tulis pertanyaan...',
                        border: OutlineInputBorder(),
                        counterText: '',
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Kirim pertanyaan',
                    onPressed: _isGenerating ? null : () => _send(),
                    icon: _isGenerating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, size: 44),
            SizedBox(height: 12),
            Text(
              'Tanyakan sesuatu kepada asisten kampus.',
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Jawaban AI dapat keliru. Verifikasi informasi penting.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.isLoading,
    required this.streamingText,
  });

  final ChatMessage message;
  final bool isLoading;
  final ValueListenable<String>? streamingText;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == ChatMessageRole.user;
    final colors = Theme.of(context).colorScheme;

    final bubble = Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isUser ? colors.primaryContainer : colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
        ),
        child: streamingText == null
            ? _messageContent(message.text)
            : ValueListenableBuilder<String>(
                valueListenable: streamingText!,
                builder: (context, text, child) => _messageContent(text),
              ),
      ),
    );

    return streamingText == null ? bubble : RepaintBoundary(child: bubble);
  }

  Widget _messageContent(String text) {
    if (isLoading && text.isEmpty) {
      return const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 10),
          Text('AI sedang menjawab...'),
        ],
      );
    }
    return SelectableText(text);
  }
}
