import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/data/repositories/profile_repository.dart';

part 'user_search_state.dart';

class UserSearchCubit extends Cubit<UserSearchState> {
  UserSearchCubit(this._repository) : super(const UserSearchInitial());

  final ProfileRepository _repository;

  // Only the answer to the latest query is shown.
  String _latestQuery = '';

  Future<void> search(String query) async {
    final trimmed = query.trim();
    _latestQuery = trimmed;

    if (trimmed.isEmpty) {
      emit(const UserSearchInitial());
      return;
    }

    emit(UserSearchLoading(trimmed));
    try {
      final users = await _repository.searchUsers(trimmed);
      if (_latestQuery == trimmed) emit(UserSearchLoaded(trimmed, users));
    } catch (_) {
      if (_latestQuery == trimmed) emit(UserSearchError(trimmed));
    }
  }

  // Ignore emits after the cubit is closed.
  @override
  void emit(UserSearchState state) {
    if (!isClosed) super.emit(state);
  }
}
