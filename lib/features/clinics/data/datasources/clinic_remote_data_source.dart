import 'package:dio/dio.dart';
import 'package:rafiq/features/clinics/data/models/clinic_model.dart';

class ClinicRemoteDataSource {
  ClinicRemoteDataSource(this._dio);

  final Dio _dio;

  static const pageSize = 50;

  /// Raw JSON items of the first page. The caller may cache them as they are.
  /// Note: for this API `skip` is the page number (starts at 1).
  Future<List<Map<String, dynamic>>> getAllClinics() async {
    final response = await _dio.get(
      '/Clinic/all',
      queryParameters: {'skip': 1, 'take': pageSize},
    );
    return _items(response.data);
  }

  Future<List<ClinicModel>> searchClinics(String keyword) async {
    final response = await _dio.get(
      '/Clinic/search',
      queryParameters: {'keyword': keyword, 'skip': 1, 'take': pageSize},
    );
    return _items(response.data).map(ClinicModel.fromJson).toList();
  }

  Future<ClinicModel> getClinicDetails(int clinicId) async {
    final response = await _dio.get('/Clinic/$clinicId');
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    return ClinicModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  List<Map<String, dynamic>> _items(dynamic body) {
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
