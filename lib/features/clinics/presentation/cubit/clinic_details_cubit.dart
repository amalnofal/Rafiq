import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/clinics/domain/repositories/clinic_repository.dart';

part 'clinic_details_state.dart';

/// Loads one clinic with its reviews. Created for each clinic profile screen.
class ClinicDetailsCubit extends Cubit<ClinicDetailsState> {
  ClinicDetailsCubit(this._repository, {required this.clinicId})
    : super(const ClinicDetailsState());

  final ClinicRepository _repository;
  final int clinicId;

  /// Reloads the clinic. On failure the old data stays on screen.
  Future<void> load() async {
    if (clinicId == 0) return;
    emit(ClinicDetailsState(details: state.details, isLoading: true));
    try {
      final details = await _repository.getClinicDetails(clinicId);
      emit(ClinicDetailsState(details: details));
    } catch (_) {
      emit(ClinicDetailsState(details: state.details));
    }
  }

  // Ignore emits after the cubit is closed.
  @override
  void emit(ClinicDetailsState state) {
    if (!isClosed) super.emit(state);
  }
}
