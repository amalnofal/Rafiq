import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/data/repositories/profile_repository.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  /// Called on logout so the next user never sees this one's data.
  void clear() => emit(ProfileInitial());

  ProfileCubit(this._repository) : super(ProfileInitial());
  UserModel? get user => state.user;

  final ProfileRepository _repository;

  /// Shows the cached profile at once, if there is one.
  void loadFromCache() {
    final user = _repository.getCachedProfile();
    if (user != null) emit(ProfileLoaded(user));
  }

  /// Fetches the fresh profile. If we already show one, a failure keeps it.
  /// Reloads the profile. Returns null on success, or the error key
  /// (`connectionError` / `unexpectedError`) when the reload failed.
  Future<String?> refresh() async {
    if (state is! ProfileLoaded) emit(ProfileLoading());
    try {
      emit(ProfileLoaded(await _repository.fetchMyProfile()));
      return null;
    } on Failure catch (f) {
      if (state is! ProfileLoaded) emit(ProfileError(_errorKey(f)));
      return _errorKey(f);
    } catch (_) {
      if (state is! ProfileLoaded) emit(const ProfileError('unexpectedError'));
      return 'unexpectedError';
    }
  }

  /// Applies edited name, email and phone to the loaded profile and caches it.
  Future<void> applyBasicInfo({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
  }) async {
    final current = user;
    if (current == null) return;
    final updated = current.copyWith(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
    );
    emit(ProfileLoaded(updated));
    await _repository.cacheProfile(updated);
  }

  /// Adds a new post of mine at the top of my profile posts.
  void addPost(PostEntity post) {
    final current = user;
    if (current == null) return;
    final posts = current.posts ?? <PostEntity>[];
    if (posts.any((p) => p.id == post.id)) return;
    emit(
      ProfileLoaded(
        current.copyWith(
          posts: [post, ...posts],
          postsCount: current.postsCount + 1,
        ),
      ),
    );
  }

  /// Removes one of my posts from my profile.
  void removePost(String postId) {
    final current = user;
    final posts = current?.posts;
    if (current == null || posts == null) return;
    if (!posts.any((p) => p.id == postId)) return;
    emit(
      ProfileLoaded(
        current.copyWith(
          posts: posts.where((p) => p.id != postId).toList(),
          postsCount: (current.postsCount - 1).clamp(0, 999999),
        ),
      ),
    );
  }

  /// Replaces a post in my profile (edit, like). Does nothing if it is not there.
  void updatePost(PostEntity updated) {
    final current = user;
    final posts = current?.posts;
    if (current == null || posts == null) return;
    final index = posts.indexWhere((p) => p.id == updated.id);
    if (index == -1) return;
    final next = List<PostEntity>.of(posts)..[index] = updated;
    emit(ProfileLoaded(current.copyWith(posts: next)));
  }

  String _errorKey(Failure f) => switch (f) {
    NetworkFailure() => 'connectionError',
    _ => 'unexpectedError',
  };

  // Ignore emits after the cubit is closed.
  @override
  void emit(ProfileState state) {
    if (!isClosed) super.emit(state);
  }
}
