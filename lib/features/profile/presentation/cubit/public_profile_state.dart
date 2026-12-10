part of 'public_profile_cubit.dart';

sealed class PublicProfileState extends Equatable {
  const PublicProfileState();

  @override
  List<Object?> get props => [];
}

class PublicProfileLoading extends PublicProfileState {
  const PublicProfileLoading();
}

class PublicProfileError extends PublicProfileState {
  const PublicProfileError(this.errorKey);

  /// `connectionError` or `unexpectedError`.
  final String errorKey;

  @override
  List<Object?> get props => [errorKey];
}

class PublicProfileLoaded extends PublicProfileState {
  const PublicProfileLoaded(
    this.user, {
    this.isFollowBusy = false,
    this.followFailed = false,
  });

  final UserModel user;
  final bool isFollowBusy;

  /// True once, right after a follow or unfollow call failed.
  final bool followFailed;

  @override
  List<Object?> get props => [user, isFollowBusy, followFailed];
}
