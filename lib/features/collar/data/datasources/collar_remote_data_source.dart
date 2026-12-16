import 'package:dio/dio.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/collar/data/models/ai_diagnosis_model.dart';
import 'package:rafiq/features/collar/data/models/collar_reading_model.dart';

class CollarRemoteDataSource {
  CollarRemoteDataSource(this._dio);

  final Dio _dio;

  /// Returns null on 204 (no new reading).
  Future<CollarReadingModel?> getLatestReading(
    int petId, {
    String? after,
  }) async {
    final response = await _dio.get(
      '/pets/$petId/latest-reading',
      queryParameters: {
        if (after != null && after.isNotEmpty) 'after': after,
      },
    );
    if (response.statusCode == 204) return null;

    final body = response.data;
    if (body is! Map || body['isSuccess'] != true) {
      throw ServerFailure(body is Map ? body['message']?.toString() : null);
    }
    final data = body['data'];
    if (data is! Map) return null;
    return CollarReadingModel.fromJson(Map<String, dynamic>.from(data));
  }

  /// A 400 means the model has too few readings yet.
  Future<AiDiagnosisModel> getAiDiagnosis(int petId) async {
    final response = await _dio.get('/pets/$petId/prediction');
    final body = response.data;
    if (body is! Map) throw const UnknownFailure();
    return AiDiagnosisModel.fromJson(Map<String, dynamic>.from(body));
  }
}
