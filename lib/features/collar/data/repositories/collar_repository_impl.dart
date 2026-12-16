import 'package:dio/dio.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/collar/data/datasources/collar_remote_data_source.dart';
import 'package:rafiq/features/collar/domain/entities/ai_diagnosis.dart';
import 'package:rafiq/features/collar/domain/entities/collar_reading.dart';
import 'package:rafiq/features/collar/domain/repositories/collar_repository.dart';

class CollarRepositoryImpl implements CollarRepository {
  CollarRepositoryImpl(this._remote);

  final CollarRemoteDataSource _remote;

  @override
  Future<CollarReading?> getLatestReading(int petId, {String? after}) =>
      _guard(() => _remote.getLatestReading(petId, after: after));

  @override
  Future<AiDiagnosis> getAiDiagnosis(int petId) =>
      _guard(() => _remote.getAiDiagnosis(petId));

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}
