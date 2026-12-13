import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_input.dart';

/// Tells whether a new (or edited) appointment overlaps one of the user's
/// active appointments on the same day.
class CheckAppointmentConflict {
  const CheckAppointmentConflict();

  /// [ignoreAppointmentId] is the appointment being edited.
  bool call({
    required List<AppointmentEntity> existing,
    required AppointmentInput input,
    int? ignoreAppointmentId,
  }) {
    if (input.startTime.isEmpty) return false;
    final newStart = _minutes(input.startTime);

    return existing.any((app) {
      if (app.id == ignoreAppointmentId) return false;
      if (app.status.isFinished) return false;
      if (app.date.split('T')[0] != input.date) return false;
      if (app.time.isEmpty) return false;

      // Closer than one session length is a conflict.
      return (_minutes(app.time) - newStart).abs() <
          input.durationInMinutes;
    });
  }

  int _minutes(String time) {
    final parts = time.split(':');
    if (parts.length < 2) return 0;
    return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
  }
}
