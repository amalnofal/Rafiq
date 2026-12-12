import 'dart:io';

import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_input.dart';

/// Clinics and their reviews. Methods throw a `Failure` on error.
abstract class ClinicRepository {
  /// The last list saved by [getAllClinics], or null when there is none.
  List<ClinicEntity>? cachedClinics();

  /// Loads the first page of all clinics and saves it for offline start.
  Future<List<ClinicEntity>> getAllClinics();

  Future<List<ClinicEntity>> searchClinics(String keyword);

  /// Full clinic data, including reviews.
  Future<ClinicEntity> getClinicDetails(int clinicId);

  /// Full clinic data for the edit form.
  Future<ClinicEntity> getClinicForEdit(int clinicId);

  Future<void> addClinic(ClinicInput input);

  Future<void> updateClinic(int clinicId, ClinicInput input);

  Future<void> uploadClinicPhoto(int clinicId, File photo);

  Future<void> deleteClinic(int clinicId);

  Future<void> addReview(int clinicId, int rating, String comment);

  Future<void> updateReview(int reviewId, int rating, String comment);

  Future<void> deleteReview(int reviewId);
}
