import 'package:dio/dio.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/community/data/datasources/comment_remote_data_source.dart';
import 'package:rafiq/features/community/data/datasources/community_local_data_source.dart';
import 'package:rafiq/features/community/data/models/comment_model.dart';
import 'package:rafiq/features/community/domain/entities/comment_entity.dart';
import 'package:rafiq/features/community/domain/repositories/comment_repository.dart';

class CommentRepositoryImpl implements CommentRepository {
  CommentRepositoryImpl(this._remote, this._local);

  static const _pageSize = 20;

  final CommentRemoteDataSource _remote;
  final CommunityLocalDataSource _local;

  @override
  Future<List<CommentEntity>> getComments(String postId, {int page = 1}) {
    return _guard(() async {
      final raw = await _remote.getComments(
        postId,
        page: page,
        pageSize: _pageSize,
      );
      final comments = raw.map(CommentModel.fromMap).toList();
      if (page == 1) {
        await _local.writeComments(
          postId,
          comments.map((c) => c.toMap()).toList(),
        );
      }
      return comments;
    });
  }

  @override
  List<CommentEntity> getCachedComments(String postId) {
    try {
      return _local.readComments(postId).map(CommentModel.fromMap).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<CommentEntity?> addComment(String postId, String text) {
    return _guard(() async {
      final raw = await _remote.addComment(postId, text);
      return raw == null ? null : CommentModel.fromMap(raw);
    });
  }

  @override
  Future<void> editComment(String commentId, String text) =>
      _guard(() => _remote.editComment(commentId, text));

  @override
  Future<void> deleteComment(String commentId) =>
      _guard(() => _remote.deleteComment(commentId));

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}
