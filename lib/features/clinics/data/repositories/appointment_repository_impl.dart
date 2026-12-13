import 'package:dio/dio.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/clinics/data/datasources/appointment_local_data_source.dart';
import 'package:rafiq/features/clinics/data/datasources/appointment_remote_data_source.dart';
import 'package:rafiq/features/clinics/data/models/appointment_model.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';
import 'package:rafiq/features/clinics/domain/repositories/appointment_repository.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  AppointmentRepositoryImpl(this._remote, this._local);

  final AppointmentRemoteDataSource _remote;
  final AppointmentLocalDataSource _local;

  @override
  List<AppointmentEntity>? cachedAppointments() {
    final raw = _local.readAppointments();
    if (raw == null) return null;
    try {
      return raw.map(AppointmentModel.fromJson).toList();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<AppointmentEntity>> getMyAppointments() => _guard(() async {
    final raw = await _remote.getMyAppointments();
    final appointments = raw.map(AppointmentModel.fromJson).toList();
    await _local.saveAppointments(raw);
    return appointments;
  });

  @override
  Future<void> approve(int appointmentId) =>
      _guard(() => _remote.approve(appointmentId));

  @override
  Future<void> reject(int appointmentId) =>
      _guard(() => _remote.reject(appointmentId));

  @override
  Future<void> complete(int appointmentId) =>
      _guard(() => _remote.complete(appointmentId));

  @override
  Future<void> delete(int appointmentId) =>
      _guard(() => _remote.delete(appointmentId));

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}
