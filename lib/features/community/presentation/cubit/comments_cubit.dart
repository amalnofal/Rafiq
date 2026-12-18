import 'dart:developer';
import 'package:equatable/equatable.dart';
import 'package:rafiq/core/error/error_key.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/community/domain/entities/comment_entity.dart';
import 'package:rafiq/features/community/domain/repositories/comment_repository.dart';
import 'package:rafiq/features/community/presentation/cubit/community_cubit.dart';
import 'package:rafiq/features/profile/domain/entities/user_entity.dart';

part 'comments_state.dart';

/// The comments of ONE post. It is created where the comments are shown
/// (the sheet or the post details screen) and closed with it.
///
/// Changes return null on success, or an error key. Adding or deleting a
/// comment also updates the comment count in [CommunityCubit].
class CommentsCubit extends Cubit<CommentsState> {
  CommentsCubit(this._repository, this._community, {required this.postId})
    : super(const CommentsState());

  static const _pageSize = 20;

  final CommentRepository _repository;
  final CommunityCubit _community;
  final String postId;

  int _page = 1;

  // Ignore emits after the cubit is closed.
  @override
  void emit(CommentsState state) {
    if (!isClosed) super.emit(state);
  }

  /// Loads the first page. If the server fails, the cached comments are used.
  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final fetched = await _repository.getComments(postId, page: 1);
      _page = 1;
      emit(
        state.copyWith(
          comments: fetched,
          isLoading: false,
          hasMore: fetched.length >= _pageSize,
        ),
      );
    } catch (e) {
      final cached = _repository.getCachedComments(postId);
      emit(
        state.copyWith(
          comments: cached,
          isLoading: false,
          hasMore: false,
          errorKey: cached.isEmpty ? errorKeyOf(e) : null,
        ),
      );
    }
  }

  /// Loads the next page. The page counter only moves on success.
  Future<void> loadMore() async {
    if (state.isFetchingMore || !state.hasMore || state.isLoading) return;
    emit(state.copyWith(isFetchingMore: true));
    try {
      final fetched = await _repository.getComments(postId, page: _page + 1);
      _page++;
      final known = state.comments.map((c) => c.id).toSet();
      emit(
        state.copyWith(
          comments: [
            ...state.comments,
            ...fetched.where((c) => !known.contains(c.id)),
          ],
          isFetchingMore: false,
          hasMore: fetched.length >= _pageSize,
        ),
      );
    } catch (_) {
      emit(state.copyWith(isFetchingMore: false));
    }
  }

  /// Shows the comment at once, then sends it.
  Future<String?> add(String text, UserEntity user) async {
    final temp = CommentEntity(
      id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
      content: text,
      createdAt: DateTime.now(),
      user: user,
      isMine: true,
    );
    emit(state.copyWith(comments: [temp, ...state.comments]));

    try {
      final created = await _repository.addComment(postId, text);
      _community.adjustCommentCount(postId, 1);

      if (created == null) {
        await _reload();
      } else {
        _replace(temp.id, created.copyWith(isMine: true));
      }
      return null;
    } catch (e) {
      emit(
        state.copyWith(
          comments: state.comments.where((c) => c.id != temp.id).toList(),
        ),
      );
      return errorKeyOf(e);
    }
  }

  Future<String?> edit(CommentEntity comment, String text) async {
    try {
      await _repository.editComment(comment.id, text);
      _replace(comment.id, comment.copyWith(content: text, isEdited: true));
      return null;
    } catch (e) {
      return errorKeyOf(e);
    }
  }

  Future<String?> delete(CommentEntity comment) async {
    try {
      await _repository.deleteComment(comment.id);
      emit(
        state.copyWith(
          comments: state.comments.where((c) => c.id != comment.id).toList(),
        ),
      );
      _community.adjustCommentCount(postId, -1);
      return null;
    } catch (e) {
      return errorKeyOf(e);
    }
  }

  // Replaces a comment by id. Does nothing if it is not there.
  void _replace(String id, CommentEntity comment) {
    final index = state.comments.indexWhere((c) => c.id == id);
    if (index == -1) return;
    final next = List<CommentEntity>.of(state.comments)..[index] = comment;
    emit(state.copyWith(comments: next));
  }

  // Reloads the first page without the loading state. Errors are ignored.
  Future<void> _reload() async {
    try {
      final fetched = await _repository.getComments(postId, page: 1);
      _page = 1;
      emit(
        state.copyWith(
          comments: fetched,
          hasMore: fetched.length >= _pageSize,
        ),
      );
    } catch (e) {
      // Not shown to the user: the list on screen is still fine.
      log('[CommentsCubit]: refreshing the comments failed: $e');
    }
  }
}
