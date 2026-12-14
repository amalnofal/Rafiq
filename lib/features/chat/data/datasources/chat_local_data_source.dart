import 'dart:convert';

import 'package:rafiq/core/helper/cache_helper.dart';

/// Offline cache for the inbox and for the messages of each chat.
class ChatLocalDataSource {
  static const _conversationsKey = 'cached_conversations';
  static String _messagesKey(String userId) => 'chat_messages_$userId';

  List<Map<String, dynamic>> readConversations() => _read(_conversationsKey);

  Future<void> writeConversations(List<Map<String, dynamic>> items) =>
      CacheHelper.saveData(key: _conversationsKey, value: json.encode(items));

  List<Map<String, dynamic>> readMessages(String userId) =>
      _read(_messagesKey(userId));

  Future<void> writeMessages(String userId, List<Map<String, dynamic>> items) =>
      CacheHelper.saveData(key: _messagesKey(userId), value: json.encode(items));

  List<Map<String, dynamic>> _read(String key) {
    final raw = CacheHelper.getData(key: key);
    if (raw is! String) return const [];
    try {
      final decoded = json.decode(raw);
      if (decoded is! List) return const [];
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return const [];
    }
  }
}
