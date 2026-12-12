/// What the doctor fills in the add/edit clinic form.
class ClinicInput {
  const ClinicInput({
    required this.name,
    required this.specialization,
    required this.address,
    required this.phone,
    required this.openingTime,
    required this.closingTime,
    required this.workingDays,
    this.description,
  });

  final String name;
  final String specialization;
  final String? description;
  final String address;
  final String phone;

  /// "HH:mm"
  final String openingTime;
  final String closingTime;

  /// Keys are English day names: Saturday ... Friday.
  final Map<String, bool> workingDays;
}
