/// What the booking forms send. Which ids are set depends on the form:
/// private appointment (pet), doctor block (clinic), owner booking (both).
class AppointmentInput {
  const AppointmentInput({
    required this.visitReason,
    required this.date,
    required this.startTime,
    this.notes,
    this.durationInMinutes = defaultDurationMinutes,
    this.petId,
    this.clinicId,
    this.phoneNumber,
  });

  /// Every session lasts 30 minutes.
  static const defaultDurationMinutes = 30;

  final String visitReason;

  /// "yyyy-MM-dd"
  final String date;

  /// "HH:mm"
  final String startTime;
  final String? notes;
  final int durationInMinutes;
  final int? petId;
  final int? clinicId;
  final String? phoneNumber;

  AppointmentInput copyWith({int? petId, int? clinicId, String? phoneNumber}) =>
      AppointmentInput(
        visitReason: visitReason,
        date: date,
        startTime: startTime,
        notes: notes,
        durationInMinutes: durationInMinutes,
        petId: petId ?? this.petId,
        clinicId: clinicId ?? this.clinicId,
        phoneNumber: phoneNumber ?? this.phoneNumber,
      );
}
