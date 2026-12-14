import 'dart:convert';

import 'package:rafiq/core/helper/cache_helper.dart';

/// Offline cache for the feed (first page) and the comments of each post.
class CommunityLocalDataSource {
  static const _feedKey = 'cached_posts';
  static String _commentsKey(String postId) => 'cached_comments_$postId';

  List<Map<String, dynamic>> readFeed() => _read(_feedKey);

  Future<void> writeFeed(List<Map<String, dynamic>> posts) =>
      CacheHelper.saveData(key: _feedKey, value: json.encode(posts));

  List<Map<String, dynamic>> readComments(String postId) =>
      _read(_commentsKey(postId));

  Future<void> writeComments(
    String postId,
    List<Map<String, dynamic>> comments,
  ) => CacheHelper.saveData(
    key: _commentsKey(postId),
    value: json.encode(comments),
  );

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
