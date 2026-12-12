import 'dart:io';

import 'package:dio/dio.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/clinics/data/datasources/clinic_local_data_source.dart';
import 'package:rafiq/features/clinics/data/datasources/clinic_remote_data_source.dart';
import 'package:rafiq/features/clinics/data/models/clinic_model.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_input.dart';
import 'package:rafiq/features/clinics/domain/repositories/clinic_repository.dart';

class ClinicRepositoryImpl implements ClinicRepository {
  ClinicRepositoryImpl(this._remote, this._local);

  final ClinicRemoteDataSource _remote;
  final ClinicLocalDataSource _local;

  @override
  List<ClinicEntity>? cachedClinics() {
    final raw = _local.readClinics();
    if (raw == null) return null;
    try {
      return raw.map(ClinicModel.fromJson).toList();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<ClinicEntity>> getAllClinics() => _guard(() async {
    final raw = await _remote.getAllClinics();
    final clinics = raw.map(ClinicModel.fromJson).toList();
    await _local.saveClinics(raw);
    return clinics;
  });

  @override
  Future<List<ClinicEntity>> searchClinics(String keyword) =>
      _guard(() => _remote.searchClinics(keyword));

  @override
  Future<ClinicEntity> getClinicDetails(int clinicId) =>
      _guard(() => _remote.getClinicDetails(clinicId));

  @override
  Future<ClinicEntity> getClinicForEdit(int clinicId) =>
      _guard(() => _remote.getClinicForEdit(clinicId));

  @override
  Future<void> addClinic(ClinicInput input) =>
      _guard(() => _remote.addClinic(input));

  @override
  Future<void> updateClinic(int clinicId, ClinicInput input) =>
      _guard(() => _remote.updateClinic(clinicId, input));

  @override
  Future<void> uploadClinicPhoto(int clinicId, File photo) =>
      _guard(() => _remote.uploadClinicPhoto(clinicId, photo));

  @override
  Future<void> deleteClinic(int clinicId) =>
      _guard(() => _remote.deleteClinic(clinicId));

  @override
  Future<void> addReview(int clinicId, int rating, String comment) =>
      _guard(() => _remote.addReview(clinicId, rating, comment));

  @override
  Future<void> updateReview(int reviewId, int rating, String comment) =>
      _guard(() => _remote.updateReview(reviewId, rating, comment));

  @override
  Future<void> deleteReview(int reviewId) =>
      _guard(() => _remote.deleteReview(reviewId));

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}
