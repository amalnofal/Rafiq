import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';

/// Read side of clinics. Methods throw a `Failure` on error.
abstract class ClinicRepository {
  /// The last list saved by [getAllClinics], or null when there is none.
  List<ClinicEntity>? cachedClinics();

  /// Loads the first page of all clinics and saves it for offline start.
  Future<List<ClinicEntity>> getAllClinics();

  Future<List<ClinicEntity>> searchClinics(String keyword);

  /// Full clinic data, including reviews.
  Future<ClinicEntity> getClinicDetails(int clinicId);
}
