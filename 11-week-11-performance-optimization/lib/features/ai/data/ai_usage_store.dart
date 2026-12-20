import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AiUsageStore {
  AiUsageStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const dailyRequestLimit = 10;
  static const cacheTtl = Duration(hours: 24);
  static const _requestDateKey = 'ai_request_date';
  static const _requestCountKey = 'ai_request_count';
  static const _maxCachedReplies = 20;

  final DateTime Function() _clock;
  final Map<String, _CachedReply> _cache = {};

  Future<bool> reserveDailyRequest() async {
    final preferences = await SharedPreferences.getInstance();
    final today = _dateKey(_clock());
    final storedDay = preferences.getString(_requestDateKey);
    final count = storedDay == today
        ? preferences.getInt(_requestCountKey) ?? 0
        : 0;

    if (count >= dailyRequestLimit) return false;

    await preferences.setString(_requestDateKey, today);
    await preferences.setInt(_requestCountKey, count + 1);
    return true;
  }

  String? cachedReply(String prompt) {
    final entry = _cache[_promptKey(prompt)];
    if (entry == null) return null;

    final age = _clock().difference(entry.createdAt);
    if (age.isNegative || age > cacheTtl) {
      _cache.remove(_promptKey(prompt));
      return null;
    }
    return entry.text;
  }

  void cacheReply(String prompt, String text) {
    final key = _promptKey(prompt);
    _cache.remove(key);
    _cache[key] = _CachedReply(text: text, createdAt: _clock());
    if (_cache.length > _maxCachedReplies) {
      _cache.remove(_cache.keys.first);
    }
  }

  static String _promptKey(String prompt) {
    final normalized = prompt.trim().toLowerCase();
    return sha256.convert(utf8.encode(normalized)).toString();
  }

  static String _dateKey(DateTime date) {
    final localDate = date.toLocal();
    return '${localDate.year.toString().padLeft(4, '0')}-'
        '${localDate.month.toString().padLeft(2, '0')}-'
        '${localDate.day.toString().padLeft(2, '0')}';
  }
}

class _CachedReply {
  const _CachedReply({required this.text, required this.createdAt});

  final String text;
  final DateTime createdAt;
}
