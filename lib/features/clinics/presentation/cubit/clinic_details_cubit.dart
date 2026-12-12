import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/clinics/domain/repositories/clinic_repository.dart';
import 'package:rafiq/features/clinics/presentation/cubit/clinic_error_key.dart';

part 'clinic_details_state.dart';

/// Loads one clinic with its reviews, and adds/edits/deletes its reviews. Created for each clinic profile screen.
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

  /// Review actions return null on success, or an error key. After a
  /// success the clinic is reloaded so the reviews and the rating are fresh.
  Future<String?> addReview(int rating, String comment) =>
      _reviewAction(() => _repository.addReview(clinicId, rating, comment));

  Future<String?> updateReview(int reviewId, int rating, String comment) =>
      _reviewAction(() => _repository.updateReview(reviewId, rating, comment));

  Future<String?> deleteReview(int reviewId) =>
      _reviewAction(() => _repository.deleteReview(reviewId));

  Future<String?> _reviewAction(Future<void> Function() call) async {
    try {
      await call();
    } catch (e) {
      return clinicErrorKey(e);
    }
    await load();
    return null;
  }

  // Ignore emits after the cubit is closed.
  @override
  void emit(ClinicDetailsState state) {
    if (!isClosed) super.emit(state);
  }
}
