import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/features/clinics/domain/repositories/appointment_repository.dart';
import 'package:rafiq/features/clinics/presentation/cubit/clinic_error_key.dart';

part 'appointments_state.dart';

/// My appointments. App-wide, because the booking dialogs (shown on the root
/// navigator) read it too. It is cleared on logout.
class AppointmentsCubit extends Cubit<AppointmentsState> {
  AppointmentsCubit(this._repository) : super(const AppointmentsState());

  final AppointmentRepository _repository;

  /// Shows the saved list at once, then loads the fresh one.
  /// A failure keeps the old list and only shows an error when it is empty.
  Future<void> load() async {
    final cached = state.appointments.isEmpty
        ? _repository.cachedAppointments()
        : null;
    emit(
      AppointmentsState(
        appointments: cached ?? state.appointments,
        isLoading: true,
      ),
    );

    try {
      final appointments = await _repository.getMyAppointments();
      emit(AppointmentsState(appointments: appointments));
    } catch (e) {
      emit(
        AppointmentsState(
          appointments: state.appointments,
          errorKey: state.appointments.isEmpty ? clinicErrorKey(e) : null,
        ),
      );
    }
  }

  /// The actions return null on success, or an error key.
  Future<String?> approve(int id) => _reload(() => _repository.approve(id));

  Future<String?> reject(int id) => _reload(() => _repository.reject(id));

  Future<String?> complete(int id) => _reload(() => _repository.complete(id));

  Future<String?> delete(int id) async {
    try {
      await _repository.delete(id);
    } catch (e) {
      return clinicErrorKey(e);
    }
    emit(
      AppointmentsState(
        appointments: [
          for (final a in state.appointments)
            if (a.id != id) a,
        ],
      ),
    );
    return null;
  }

  /// Forgets everything (logout).
  void clear() => emit(const AppointmentsState());

  Future<String?> _reload(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      return clinicErrorKey(e);
    }
    await load();
    return null;
  }

  // Ignore emits after the cubit is closed.
  @override
  void emit(AppointmentsState state) {
    if (!isClosed) super.emit(state);
  }
}
