import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_input.dart';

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

  /// A private appointment for one of my pets.
  Future<void> addPrivateAppointment(AppointmentInput input);

  /// A doctor blocks a time in his own clinic.
  Future<void> addDoctorClinicAppointment(AppointmentInput input);

  /// Books a pet in a clinic. With [approveAfterBooking] (the doctor books in
  /// his own clinic) the appointment is approved right away; a failure of
  /// that second call is ignored.
  Future<void> bookClinicAppointment(
    AppointmentInput input, {
    bool approveAfterBooking = false,
  });

  Future<void> updateAppointment(int appointmentId, AppointmentInput input);

  /// Free start times of a clinic on [date] ("yyyy-MM-dd").
  Future<List<String>> getAvailableSlots(int clinicId, String date);
}
