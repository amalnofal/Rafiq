import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/clinics/domain/repositories/clinic_repository.dart';

part 'clinics_state.dart';

/// The public clinics list and its search.
class ClinicsCubit extends Cubit<ClinicsState> {
  ClinicsCubit(this._repository) : super(const ClinicsState());

  final ClinicRepository _repository;

  /// Shows the saved list at once, then loads the fresh one.
  /// A failure keeps the old list and only shows an error when it is empty.
  Future<void> load() async {
    final cached = state.clinics.isEmpty ? _repository.cachedClinics() : null;
    emit(
      state.copyWith(
        clinics: cached,
        isLoading: true,
        clearError: true,
      ),
    );

    try {
      final clinics = await _repository.getAllClinics();
      emit(state.copyWith(clinics: clinics, isLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorKey: state.clinics.isEmpty ? _errorKey(e) : null,
        ),
      );
    }
  }

  Future<void> search(String keyword) async {
    final query = keyword.trim();
    if (query.isEmpty) {
      clearSearch();
      return;
    }

    emit(state.copyWith(query: query, isSearching: true));
    try {
      final results = await _repository.searchClinics(query);
      if (state.query != query) return; // a newer search started
      emit(state.copyWith(searchResults: results, isSearching: false));
    } catch (_) {
      if (state.query != query) return;
      emit(state.copyWith(searchResults: const [], isSearching: false));
    }
  }

  void clearSearch() {
    emit(
      state.copyWith(
        query: '',
        searchResults: const [],
        isSearching: false,
      ),
    );
  }

  String _errorKey(Object e) => switch (e) {
    NetworkFailure() => 'connectionError',
    UnauthorizedFailure() => 'sessionExpired',
    ServerFailure() => 'serverError',
    _ => 'unexpectedError',
  };

  // Ignore emits after the cubit is closed.
  @override
  void emit(ClinicsState state) {
    if (!isClosed) super.emit(state);
  }
}
