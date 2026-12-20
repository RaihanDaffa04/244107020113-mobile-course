import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'ai_usage_store.dart';

class AiChatException implements Exception {
  const AiChatException(this.message);

  final String message;

  @override
  String toString() => message;
}

class GeminiChatService {
  GeminiChatService({
    required this.readApiKey,
    required this.usageStore,
    required this.client,
  });

  static const maxPromptLength = 2000;
  static const _model = 'gemini-3.8-flash';
  static const _requestTimeout = Duration(seconds: 45);

  final Future<String?> Function() readApiKey;
  final AiUsageStore usageStore;
  final http.Client client;

  Stream<String> reply(String prompt, {bool bypassCache = false}) async* {
    final question = prompt.trim();
    if (question.isEmpty) {
      throw const AiChatException('Tulis pertanyaan terlebih dahulu.');
    }
    if (question.length > maxPromptLength) {
      throw const AiChatException(
        'Pertanyaan terlalu panjang. Batasnya 2.000 karakter.',
      );
    }

    if (!bypassCache) {
      final cached = usageStore.cachedReply(question);
      if (cached != null) {
        yield cached;
        return;
      }
    }

    final apiKey = (await readApiKey())?.trim();
    if (apiKey == null || apiKey.isEmpty) {
      throw const AiChatException(
        'API key belum diatur. Tambahkan Gemini API key di Pengaturan.',
      );
    }
    if (!await usageStore.reserveDailyRequest()) {
      throw const AiChatException(
        'Batas 10 pertanyaan AI per hari tercapai. Coba lagi besok.',
      );
    }

    final request =
        http.Request(
            'POST',
            Uri.https(
              'generativelanguage.googleapis.com',
              '/v1beta/models/$_model:streamGenerateContent',
              {'alt': 'sse'},
            ),
          )
          ..headers.addAll({
            'Accept': 'text/event-stream',
            'Content-Type': 'application/json',
            'x-goog-api-key': apiKey,
          })
          ..body = jsonEncode({
            'systemInstruction': {
              'parts': [
                {
                  'text':
                      'Kamu adalah asisten kampus yang ramah. Jawab dalam Bahasa '
                      'Indonesia dengan ringkas dan jelas. Jika tidak yakin, '
                      'katakan bahwa informasi perlu diverifikasi. Jangan meminta '
                      'atau mengulang data pribadi yang tidak diperlukan.',
                },
              ],
            },
            'contents': [
              {
                'role': 'user',
                'parts': [
                  {'text': question},
                ],
              },
            ],
            'generationConfig': {'temperature': 0.4, 'maxOutputTokens': 512},
          });

    final http.StreamedResponse response;
    try {
      response = await client.send(request).timeout(_requestTimeout);
    } on TimeoutException {
      throw const AiChatException(
        'Koneksi ke Gemini melewati batas waktu. Periksa internet emulator.',
      );
    } on http.ClientException catch (error) {
      throw AiChatException('Koneksi ke Gemini gagal: ${error.message}');
    }
    if (response.statusCode != 200) {
      await response.stream.drain<void>();
      throw AiChatException(_messageForStatus(response.statusCode));
    }

    final completeReply = StringBuffer();
    try {
      await for (final line
          in response.stream
              .transform(utf8.decoder)
              .transform(const LineSplitter())
              .timeout(_requestTimeout)) {
        if (!line.startsWith('data:')) continue;
        final payload = line.substring(5).trim();
        if (payload.isEmpty || payload == '[DONE]') continue;

        final dynamic decoded;
        try {
          decoded = jsonDecode(payload);
        } on FormatException {
          throw const AiChatException('Respons AI tidak dapat dibaca.');
        }
        if (decoded is! Map<String, dynamic>) {
          throw const AiChatException('Format respons AI tidak valid.');
        }
        if (decoded.containsKey('error')) {
          throw const AiChatException(
            'Layanan AI menolak permintaan. Periksa API key dan coba lagi.',
          );
        }

        final candidates = decoded['candidates'];
        if (candidates is! List || candidates.isEmpty) continue;
        final candidate = candidates.first;
        final content = candidate is Map ? candidate['content'] : null;
        final parts = content is Map ? content['parts'] : null;
        if (parts is! List) continue;

        for (final part in parts) {
          final text = part is Map ? part['text'] : null;
          if (text is String && text.isNotEmpty) {
            completeReply.write(text);
            yield text;
          }
        }
      }
    } on TimeoutException {
      throw const AiChatException(
        'Respons AI terlalu lama. Periksa koneksi lalu coba lagi.',
      );
    } on http.ClientException catch (error) {
      throw AiChatException(
        'Koneksi terputus saat menerima jawaban: ${error.message}',
      );
    }

    final answer = completeReply.toString().trim();
    if (answer.isEmpty) {
      throw const AiChatException('AI tidak mengembalikan jawaban teks.');
    }
    usageStore.cacheReply(question, answer);
  }

  static String _messageForStatus(int statusCode) {
    if (statusCode == 400) {
      return 'Permintaan ditolak. Periksa format pertanyaan atau model AI.';
    }
    if (statusCode == 401 || statusCode == 403) {
      return 'API key tidak valid atau tidak memiliki akses ke Gemini.';
    }
    if (statusCode == 404) {
      return 'Model Gemini tidak ditemukan. Periksa akses project API key dan '
          'pastikan Gemini API aktif.';
    }
    if (statusCode == 429) {
      return 'Kuota Gemini sedang habis. Coba lagi nanti.';
    }
    if (statusCode >= 500) {
      return 'Layanan AI sedang bermasalah. Coba lagi nanti.';
    }
    return 'Permintaan AI gagal (HTTP $statusCode). Coba lagi.';
  }
}
