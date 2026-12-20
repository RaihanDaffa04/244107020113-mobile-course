import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week5_offline_notes/features/ai/data/ai_usage_store.dart';
import 'package:week5_offline_notes/features/ai/data/gemini_chat_service.dart';
import 'package:week5_offline_notes/features/ai/presentation/pages/ai_chat_page.dart';
import 'package:week5_offline_notes/features/ai/presentation/providers/ai_providers.dart';

void main() {
  testWidgets('renders streamed text in the assistant bubble', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final usageStore = AiUsageStore();
    final service = _FakeGeminiChatService(usageStore);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          aiApiKeyConfiguredProvider.overrideWith((ref) async => true),
          aiUsageStoreProvider.overrideWithValue(usageStore),
          geminiChatServiceProvider.overrideWithValue(service),
        ],
        child: const MaterialApp(home: AiChatPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Halo');
    await tester.tap(find.byTooltip('Kirim pertanyaan'));
    await tester.pumpAndSettle();

    expect(find.text('Halo dari Gemini.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeGeminiChatService extends GeminiChatService {
  _FakeGeminiChatService(AiUsageStore usageStore)
    : super(
        readApiKey: () async => 'test-key',
        usageStore: usageStore,
        client: MockClient((request) async => http.Response('', 200)),
      );

  @override
  Stream<String> reply(String prompt, {bool bypassCache = false}) async* {
    yield 'Halo ';
    yield 'dari Gemini.';
  }
}
