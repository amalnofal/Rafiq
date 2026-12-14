import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/data/repositories/profile_repository.dart';

part 'public_profile_state.dart';

/// Another user's profile: loading it and following or unfollowing them.
class PublicProfileCubit extends Cubit<PublicProfileState> {
  PublicProfileCubit(
    this._repository, {
    required this.userId,
    required this.loadPostDetails,
  }) : super(const PublicProfileLoading());

  final ProfileRepository _repository;
  final String userId;

  /// Loads the full version of a post. Returns null when it fails.
  final Future<PostEntity?> Function(String postId) loadPostDetails;

  /// Loads the profile. A reload keeps the current content on failure.
  Future<void> load() async {
    final hasContent = state is PublicProfileLoaded;
    if (!hasContent) emit(const PublicProfileLoading());

    try {
      final fetched = await _repository.fetchUserProfile(userId);

      final posts = <PostEntity>[];
      for (final post in fetched.posts ?? <PostEntity>[]) {
        posts.add(await loadPostDetails(post.id) ?? post);
      }

      emit(PublicProfileLoaded(fetched.copyWith(posts: posts)));
    } on Failure catch (f) {
      if (!hasContent) emit(PublicProfileError(_errorKey(f)));
    } catch (_) {
      if (!hasContent) emit(const PublicProfileError('unexpectedError'));
    }
  }

  Future<void> toggleFollow() async {
    final current = state;
    if (current is! PublicProfileLoaded || current.isFollowBusy) return;

    final user = current.user;
    emit(PublicProfileLoaded(user, isFollowBusy: true));

    try {
      if (user.isFollowing) {
        await _repository.unfollowUser(userId);
      } else {
        await _repository.followUser(userId);
      }
      final delta = user.isFollowing ? -1 : 1;
      emit(
        PublicProfileLoaded(
          user.copyWith(
            isFollowing: !user.isFollowing,
            followersCount: (user.followersCount + delta).clamp(0, 999999),
          ),
        ),
      );
    } on Failure catch (f) {
      emit(PublicProfileLoaded(user, followFailed: f is! NetworkFailure));
    } catch (_) {
      emit(PublicProfileLoaded(user, followFailed: true));
    }
  }

  String _errorKey(Failure f) => switch (f) {
    NetworkFailure() => 'connectionError',
    _ => 'unexpectedError',
  };

  // Ignore emits after the cubit is closed.
  @override
  void emit(PublicProfileState state) {
    if (!isClosed) super.emit(state);
  }
}
