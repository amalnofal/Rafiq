import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/enums/post_category.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/community/domain/repositories/post_repository.dart';
import 'package:rafiq/features/community/presentation/cubit/community_error_key.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';

part 'community_state.dart';

/// The community feed and every change to a post (create, edit, delete,
/// like). It is app-wide because the feed, the profile and the post details
/// all read the same posts. Cleared on logout.
///
/// Changes that can fail return null on success, or an error key.
/// Every change to one of my posts is also sent to [ProfileCubit].
class CommunityCubit extends Cubit<CommunityState> {
  CommunityCubit(this._repository, this._profile)
    : super(const CommunityState());

  static const _pageSize = 10;

  final PostRepository _repository;
  final ProfileCubit _profile;

  int _page = 1;

  // Ignore emits after the cubit is closed.
  @override
  void emit(CommunityState state) {
    if (!isClosed) super.emit(state);
  }

  // ---------- Feed ----------

  /// Loads the first page. The cached feed is shown first when there are no
  /// posts yet. A failure keeps the posts that are already shown.
  Future<void> load() async {
    if (state.posts.isEmpty) {
      final cached = _repository.getCachedFeed();
      emit(
        state.copyWith(
          posts: cached,
          isLoading: cached.isEmpty,
          clearError: true,
        ),
      );
    } else {
      emit(state.copyWith(clearError: true));
    }

    try {
      final fetched = await _repository.getFeed(page: 1, pageSize: _pageSize);
      _page = 1;
      // Posts that are still uploading stay on top.
      final local = state.posts.where((p) => p.isLocalOnly);
      emit(
        state.copyWith(
          posts: [...local, ...fetched],
          isLoading: false,
          hasMore: fetched.length >= _pageSize,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorKey: state.posts.isEmpty ? communityErrorKey(e) : null,
        ),
      );
    }
  }

  /// Loads the next page. The page counter only moves on success.
  Future<void> loadMore() async {
    if (state.isFetchingMore || !state.hasMore || state.isLoading) return;
    emit(state.copyWith(isFetchingMore: true));

    try {
      final fetched = await _repository.getFeed(
        page: _page + 1,
        pageSize: _pageSize,
      );
      _page++;
      final known = state.posts.map((p) => p.id).toSet();
      emit(
        state.copyWith(
          posts: [...state.posts, ...fetched.where((p) => !known.contains(p.id))],
          isFetchingMore: false,
          hasMore: fetched.length >= _pageSize,
        ),
      );
    } catch (_) {
      emit(state.copyWith(isFetchingMore: false));
    }
  }

  // ---------- Create (background upload) ----------

  /// Shows [tempPost] at the top of the feed and uploads it in the background.
  Future<void> createPost({
    required PostEntity tempPost,
    required List<File> mediaFiles,
  }) async {
    if (!state.posts.any((p) => p.id == tempPost.id)) {
      emit(state.copyWith(posts: [tempPost, ...state.posts]));
    }
    await _upload(tempPost, mediaFiles);
  }

  /// Tries again to upload a post that failed.
  Future<void> retryUpload(PostEntity failed) async {
    _replaceInFeed(
      failed.copyWith(isUploading: true, isUploadFailed: false),
    );
    final files = failed.media.map((m) => File(m.url)).toList();
    await _upload(failed, files);
  }

  /// Removes a local post (cancel an upload).
  void cancelUpload(String postId) {
    emit(
      state.copyWith(posts: state.posts.where((p) => p.id != postId).toList()),
    );
  }

  Future<void> _upload(PostEntity temp, List<File> files) async {
    try {
      final created = await _repository.createPost(
        text: temp.text,
        categories: temp.categories,
        mediaFiles: files,
      );

      if (created == null) {
        // The server did not send the post back: reload to get it.
        cancelUpload(temp.id);
        await load();
        await _profile.refresh();
        return;
      }

      final index = state.posts.indexWhere((p) => p.id == temp.id);
      final next = List<PostEntity>.of(state.posts);
      if (index == -1) {
        next.insert(0, created);
      } else {
        next[index] = created;
      }
      emit(state.copyWith(posts: next));
      _profile.addPost(created);
    } catch (_) {
      _replaceInFeed(temp.copyWith(isUploading: false, isUploadFailed: true));
    }
  }

  // ---------- Edit, delete, like ----------

  Future<String?> updatePost({
    required PostEntity post,
    required String text,
    required List<PostCategory> categories,
    List<File> newMediaFiles = const [],
    List<int> mediaIdsToRemove = const [],
  }) async {
    emit(state.copyWith(isBusy: true));
    try {
      await _repository.updatePost(
        postId: post.id,
        text: text,
        categories: categories,
        newMediaFiles: newMediaFiles,
        mediaIdsToRemove: mediaIdsToRemove,
      );

      // Load the real media. If that fails, keep the new text locally.
      PostEntity updated;
      try {
        updated = await _repository.getPostDetails(post.id);
      } catch (_) {
        updated = post.copyWith(text: text);
      }
      _applyUpdate(updated.copyWith(categories: categories));
      return null;
    } catch (e) {
      return communityErrorKey(e);
    } finally {
      emit(state.copyWith(isBusy: false));
    }
  }

  Future<String?> deletePost(PostEntity post) async {
    emit(state.copyWith(isBusy: true));
    try {
      if (!post.isLocalOnly) await _repository.deletePost(post.id);
      emit(
        state.copyWith(
          posts: state.posts.where((p) => p.id != post.id).toList(),
        ),
      );
      _profile.removePost(post.id);
      return null;
    } catch (e) {
      return communityErrorKey(e);
    } finally {
      emit(state.copyWith(isBusy: false));
    }
  }

  /// Likes or unlikes at once, and goes back if the server refuses.
  Future<void> toggleLike(String postId) async {
    final original = findPost(postId);
    if (original == null) return;

    final wasLiked = original.isLiked;
    _applyUpdate(
      original.copyWith(
        isLiked: !wasLiked,
        likesCount: wasLiked
            ? (original.likesCount - 1).clamp(0, 999999)
            : original.likesCount + 1,
      ),
    );

    try {
      if (wasLiked) {
        await _repository.unlikePost(postId);
      } else {
        await _repository.likePost(postId);
      }
    } catch (_) {
      _applyUpdate(original);
    }
  }

  // ---------- Details and comment counts ----------

  /// Loads the full version of a post and updates it everywhere.
  /// Returns null when it fails.
  Future<PostEntity?> loadPostDetails(String postId) async {
    try {
      final full = await _repository.getPostDetails(postId);
      _applyUpdate(full);
      return full;
    } catch (_) {
      return null;
    }
  }

  /// Changes the comment count of a post by [delta] (+1 / -1).
  void adjustCommentCount(String postId, int delta) {
    final post = findPost(postId);
    if (post == null) return;
    _applyUpdate(
      post.copyWith(
        commentsCount: (post.commentsCount + delta).clamp(0, 999999),
      ),
    );
  }

  /// A post from the feed, or from my profile if it is not in the feed.
  PostEntity? findPost(String postId) {
    for (final p in state.posts) {
      if (p.id == postId) return p;
    }
    for (final p in _profile.user?.posts ?? const <PostEntity>[]) {
      if (p.id == postId) return p;
    }
    return null;
  }

  /// Forgets the feed (logout).
  void clear() {
    _page = 1;
    emit(const CommunityState());
  }

  // Replaces a post in the feed (if it is there) and in my profile.
  void _applyUpdate(PostEntity post) {
    _replaceInFeed(post);
    _profile.updatePost(post);
  }

  void _replaceInFeed(PostEntity post) {
    final index = state.posts.indexWhere((p) => p.id == post.id);
    if (index == -1) return;
    final next = List<PostEntity>.of(state.posts)..[index] = post;
    emit(state.copyWith(posts: next));
  }
}
