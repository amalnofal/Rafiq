import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';

/// My appointments (owner or doctor). Methods throw a `Failure` on error.
abstract class AppointmentRepository {
  /// The last list saved by [getMyAppointments], or null when there is none.
  List<AppointmentEntity>? cachedAppointments();

  /// Loads my appointments and saves them for offline start.
  Future<List<AppointmentEntity>> getMyAppointments();

  Future<void> approve(int appointmentId);

  Future<void> reject(int appointmentId);

  Future<void> complete(int appointmentId);

  Future<void> delete(int appointmentId);
}
