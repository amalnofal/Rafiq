import 'dart:io';

import 'package:rafiq/core/enums/post_category.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';

/// Posts and the community feed. Methods throw a `Failure` on error.
abstract class PostRepository {
  /// One page of the feed. Page 1 also refreshes the cache.
  Future<List<PostEntity>> getFeed({required int page, required int pageSize});

  /// The last cached first page of the feed (empty if none).
  List<PostEntity> getCachedFeed();

  /// Creates a post. Returns the new post, or null when the server did not
  /// send it back (the caller should reload the feed).
  Future<PostEntity?> createPost({
    required String text,
    required List<PostCategory> categories,
    List<File> mediaFiles = const [],
  });

  Future<void> updatePost({
    required String postId,
    required String text,
    required List<PostCategory> categories,
    List<File> newMediaFiles = const [],
    List<int> mediaIdsToRemove = const [],
  });

  Future<void> deletePost(String postId);

  Future<void> likePost(String postId);

  Future<void> unlikePost(String postId);

  /// The full version of a post.
  Future<PostEntity> getPostDetails(String postId);
}
