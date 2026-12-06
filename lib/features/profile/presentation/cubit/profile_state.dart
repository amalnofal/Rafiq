part of 'profile_cubit.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  /// The loaded user, or null while loading, on error, or before the first load.
  UserModel? get user => null;

  @override
  List<Object?> get props => [];
}

final class ProfileInitial extends ProfileState {}

final class ProfileLoading extends ProfileState {}

final class ProfileLoaded extends ProfileState {
  const ProfileLoaded(this.user);

  @override
  final UserModel user;

  @override
  List<Object?> get props => [user];
}

final class ProfileError extends ProfileState {
  const ProfileError(this.errorKey);

  final String errorKey;

  @override
  List<Object?> get props => [errorKey];
}
