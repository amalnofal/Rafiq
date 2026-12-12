/// A medical record or an upcoming appointment shown on a pet profile.
class PetVisit {
  const PetVisit({
    required this.visitReason,
    required this.date,
    required this.time,
  });

  final String visitReason;

  /// Raw date text from the server (ISO). Empty when missing.
  final String date;

  /// Raw start time text from the server. Empty when missing.
  final String time;
}
