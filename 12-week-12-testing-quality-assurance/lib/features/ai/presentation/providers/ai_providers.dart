import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../data/ai_key_store.dart';
import '../../data/ai_usage_store.dart';
import '../../data/gemini_chat_service.dart';

final aiKeyStoreProvider = Provider<AiKeyStore>((ref) {
  return const AiKeyStore();
});

final aiApiKeyConfiguredProvider = FutureProvider<bool>((ref) async {
  final key = await ref.watch(aiKeyStoreProvider).readApiKey();
  return key != null && key.isNotEmpty;
});

final aiUsageStoreProvider = Provider<AiUsageStore>((ref) {
  return AiUsageStore();
});

final geminiChatServiceProvider = Provider<GeminiChatService>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return GeminiChatService(
    readApiKey: ref.watch(aiKeyStoreProvider).readApiKey,
    usageStore: ref.watch(aiUsageStoreProvider),
    client: client,
  );
});
