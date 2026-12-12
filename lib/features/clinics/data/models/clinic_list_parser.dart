import 'package:rafiq/features/clinics/data/models/clinic_model.dart';

/// Reads my clinics out of the profile response (`doctorDetails.clinics`).
/// The newest clinic comes last in the response, so the list is reversed.
List<ClinicModel> parseClinics(Map<String, dynamic>? doctorDetails) {
  final raw = doctorDetails?['clinics'];
  if (raw is! List) return const [];
  return [
    for (final clinic in raw.reversed)
      if (clinic is Map) ClinicModel.fromJson(Map<String, dynamic>.from(clinic)),
  ];
}
