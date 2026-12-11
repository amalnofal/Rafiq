import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/data/repositories/profile_repository.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  /// Temporary: UserProvider writes its edits here until it is removed.
  void setUser(UserModel user) => emit(ProfileLoaded(user));

  /// Called on logout so the next user never sees this one's data.
  void clear() {
    _hasFreshProfile = false;
    emit(ProfileInitial());
  }

  ProfileCubit(this._repository) : super(ProfileInitial());
  UserModel? get user => state.user;

  final ProfileRepository _repository;

  /// True once the profile was loaded from the server in this session.
  /// A cached profile is not fresh: it may miss counts and posts.
  bool _hasFreshProfile = false;
  bool get hasFreshProfile => _hasFreshProfile;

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
      _hasFreshProfile = true;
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
