part of 'clinics_cubit.dart';

class ClinicsState extends Equatable {
  const ClinicsState({
    this.clinics = const [],
    this.searchResults = const [],
    this.query = '',
    this.isLoading = false,
    this.isSearching = false,
    this.errorKey,
  });

  final List<ClinicEntity> clinics;
  final List<ClinicEntity> searchResults;

  /// The keyword of the current search. Empty when not searching.
  final String query;
  final bool isLoading;
  final bool isSearching;

  /// Set when the last load failed and there is nothing to show.
  final String? errorKey;

  bool get hasQuery => query.isNotEmpty;

  /// What the list should show now.
  List<ClinicEntity> get visibleClinics => hasQuery ? searchResults : clinics;

  ClinicsState copyWith({
    List<ClinicEntity>? clinics,
    List<ClinicEntity>? searchResults,
    String? query,
    bool? isLoading,
    bool? isSearching,
    String? errorKey,
    bool clearError = false,
  }) => ClinicsState(
    clinics: clinics ?? this.clinics,
    searchResults: searchResults ?? this.searchResults,
    query: query ?? this.query,
    isLoading: isLoading ?? this.isLoading,
    isSearching: isSearching ?? this.isSearching,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
  );

  @override
  List<Object?> get props => [
    clinics,
    searchResults,
    query,
    isLoading,
    isSearching,
    errorKey,
  ];
}
