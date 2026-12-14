import 'dart:io';

import 'package:dio/dio.dart';
import 'package:rafiq/core/enums/post_category.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/community/data/datasources/community_local_data_source.dart';
import 'package:rafiq/features/community/data/datasources/post_remote_data_source.dart';
import 'package:rafiq/features/community/data/models/post_model.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/community/domain/repositories/post_repository.dart';

class PostRepositoryImpl implements PostRepository {
  PostRepositoryImpl(this._remote, this._local);

  final PostRemoteDataSource _remote;
  final CommunityLocalDataSource _local;

  @override
  Future<List<PostEntity>> getFeed({required int page, required int pageSize}) {
    return _guard(() async {
      final raw = await _remote.getFeed(page: page, pageSize: pageSize);
      final posts = raw.map(PostModel.fromMap).toList();
      if (page == 1) {
        await _local.writeFeed(posts.map((p) => p.toMap()).toList());
      }
      return posts;
    });
  }

  @override
  List<PostEntity> getCachedFeed() {
    try {
      return _local.readFeed().map(PostModel.fromMap).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<PostEntity?> createPost({
    required String text,
    required List<PostCategory> categories,
    List<File> mediaFiles = const [],
  }) {
    return _guard(() async {
      final raw = await _remote.createPost(
        text: text,
        categoryFlags: categories.toRequestFlags(),
        mediaFiles: mediaFiles,
      );
      if (raw == null) return null;

      final post = PostModel.fromMap(raw);

      // The server saved the post but lost the media: undo it and fail.
      if (mediaFiles.isNotEmpty && post.media.isEmpty) {
        await _remote.deletePost(post.id);
        throw const ServerFailure('Server saved post without media');
      }
      return post;
    });
  }

  @override
  Future<void> updatePost({
    required String postId,
    required String text,
    required List<PostCategory> categories,
    List<File> newMediaFiles = const [],
    List<int> mediaIdsToRemove = const [],
  }) {
    return _guard(
      () => _remote.updatePost(
        postId: postId,
        text: text,
        categoryFlags: categories.toRequestFlags(),
        newMediaFiles: newMediaFiles,
        mediaIdsToRemove: mediaIdsToRemove,
      ),
    );
  }

  @override
  Future<void> deletePost(String postId) =>
      _guard(() => _remote.deletePost(postId));

  @override
  Future<void> likePost(String postId) =>
      _guard(() => _remote.likePost(postId));

  @override
  Future<void> unlikePost(String postId) =>
      _guard(() => _remote.unlikePost(postId));

  @override
  Future<PostEntity> getPostDetails(String postId) => _guard(
    () async => PostModel.fromMap(await _remote.getPostDetails(postId)),
  );

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}
