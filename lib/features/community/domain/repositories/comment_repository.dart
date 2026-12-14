import 'package:rafiq/features/community/domain/entities/comment_entity.dart';

/// Comments of a post. Methods throw a `Failure` on error.
abstract class CommentRepository {
  /// One page of comments. Page 1 also refreshes the cache.
  Future<List<CommentEntity>> getComments(String postId, {int page = 1});

  /// The last cached first page of comments (empty if none).
  List<CommentEntity> getCachedComments(String postId);

  /// Adds a comment. Returns it, or null when the server did not send it back.
  Future<CommentEntity?> addComment(String postId, String text);

  Future<void> editComment(String commentId, String text);

  Future<void> deleteComment(String commentId);
}
