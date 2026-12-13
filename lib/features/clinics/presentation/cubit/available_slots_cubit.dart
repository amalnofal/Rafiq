import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/clinics/domain/repositories/appointment_repository.dart';
import 'package:rafiq/features/clinics/domain/usecases/filter_available_slots.dart';

part 'available_slots_state.dart';

/// The free times of a clinic for the booking form. Created per dialog.
class AvailableSlotsCubit extends Cubit<AvailableSlotsState> {
  AvailableSlotsCubit(this._repository, this._filter)
    : super(const AvailableSlotsState());

  final AppointmentRepository _repository;
  final FilterAvailableSlots _filter;

  int _request = 0;

  /// [keepTime] is the time of the appointment being edited.
  /// A failure shows an empty list, like "no free times".
  Future<void> load(int clinicId, DateTime date, {String? keepTime}) async {
    final request = ++_request;
    emit(const AvailableSlotsState(isLoading: true));

    List<String> slots;
    try {
      final all = await _repository.getAvailableSlots(
        clinicId,
        _apiDate(date),
      );
      slots = _filter(
        slots: all,
        date: date,
        now: DateTime.now(),
        keepTime: keepTime,
      );
    } catch (_) {
      slots = const [];
    }

    if (request != _request || isClosed) return; // a newer load started
    emit(AvailableSlotsState(slots: slots));
  }

  String _apiDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
