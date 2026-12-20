import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:week5_offline_notes/features/ai/data/ai_usage_store.dart';
import 'package:week5_offline_notes/features/ai/data/gemini_chat_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('streams Gemini text and reuses an exact cached question', () async {
    var requests = 0;
    final client = _FakeClient((request) async {
      requests++;
      expect(request.headers['x-goog-api-key'], 'test-key');
      expect(request.url.queryParameters, containsPair('alt', 'sse'));
      expect(
        request.url.path,
        contains('/models/gemini-3.8-flash:streamGenerateContent'),
      );
      final events = [
        {
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'Halo '},
                ],
              },
            },
          ],
        },
        {
          'candidates': [
            {
              'content': {
                'parts': [
                  {'text': 'kampus!'},
                ],
              },
            },
          ],
        },
      ].map((event) => 'data: ${jsonEncode(event)}\n\n').join();
      return http.StreamedResponse(
        Stream.value(utf8.encode(events)),
        200,
        headers: {'content-type': 'text/event-stream'},
      );
    });

    final service = GeminiChatService(
      readApiKey: () async => 'test-key',
      usageStore: AiUsageStore(),
      client: client,
    );

    final chunks = await service.reply('Apa kabar?').toList();
    expect(chunks.join(), 'Halo kampus!');

    final cachedChunks = await service.reply(' Apa kabar? ').toList();
    expect(cachedChunks.join(), 'Halo kampus!');
    expect(requests, 1);
  });

  test(
    'maps quota errors to a friendly message without exposing response body',
    () async {
      final client = _FakeClient((request) async {
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"error":{"message":"private response"}}')),
          429,
        );
      });
      final service = GeminiChatService(
        readApiKey: () async => 'test-key',
        usageStore: AiUsageStore(),
        client: client,
      );

      await expectLater(
        service.reply('Pertanyaan?').toList(),
        throwsA(
          isA<AiChatException>()
              .having(
                (error) => error.message,
                'message',
                contains('Kuota Gemini'),
              )
              .having(
                (error) => error.message,
                'message',
                isNot(contains('private response')),
              ),
        ),
      );
    },
  );

  test('explains a missing model on HTTP 404', () async {
    final service = GeminiChatService(
      readApiKey: () async => 'test-key',
      usageStore: AiUsageStore(),
      client: _FakeClient((request) async {
        return http.StreamedResponse(const Stream.empty(), 404);
      }),
    );

    await expectLater(
      service.reply('Pertanyaan?').toList(),
      throwsA(
        isA<AiChatException>().having(
          (error) => error.message,
          'message',
          contains('Model Gemini tidak ditemukan'),
        ),
      ),
    );
  });

  test('surfaces a safe diagnostic for connection failures', () async {
    final service = GeminiChatService(
      readApiKey: () async => 'test-key',
      usageStore: AiUsageStore(),
      client: _FakeClient((request) async {
        throw http.ClientException('Failed host lookup');
      }),
    );

    await expectLater(
      service.reply('Pertanyaan?').toList(),
      throwsA(
        isA<AiChatException>().having(
          (error) => error.message,
          'message',
          contains('Failed host lookup'),
        ),
      ),
    );
  });

  test('rejects a missing API key before making a network request', () async {
    var requests = 0;
    final service = GeminiChatService(
      readApiKey: () async => null,
      usageStore: AiUsageStore(),
      client: _FakeClient((request) async {
        requests++;
        return http.StreamedResponse(const Stream.empty(), 200);
      }),
    );

    await expectLater(
      service.reply('Pertanyaan?').toList(),
      throwsA(
        isA<AiChatException>().having(
          (error) => error.message,
          'message',
          contains('API key belum diatur'),
        ),
      ),
    );
    expect(requests, 0);
  });
}

class _FakeClient extends http.BaseClient {
  _FakeClient(this._send);

  final Future<http.StreamedResponse> Function(http.BaseRequest) _send;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    return _send(request);
  }
}
