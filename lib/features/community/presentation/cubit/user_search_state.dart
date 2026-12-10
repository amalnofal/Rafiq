part of 'user_search_cubit.dart';

sealed class UserSearchState extends Equatable {
  const UserSearchState();

  @override
  List<Object?> get props => [];
}

/// Nothing typed yet.
class UserSearchInitial extends UserSearchState {
  const UserSearchInitial();
}

class UserSearchLoading extends UserSearchState {
  const UserSearchLoading(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

class UserSearchLoaded extends UserSearchState {
  const UserSearchLoaded(this.query, this.users);

  final String query;
  final List<UserModel> users;

  @override
  List<Object?> get props => [query, users];
}

class UserSearchError extends UserSearchState {
  const UserSearchError(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}
