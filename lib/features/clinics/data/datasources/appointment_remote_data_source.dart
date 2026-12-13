import 'package:dio/dio.dart';

class AppointmentRemoteDataSource {
  AppointmentRemoteDataSource(this._dio);

  final Dio _dio;

  /// Raw JSON items, so the caller can cache them as they are.
  Future<List<Map<String, dynamic>>> getMyAppointments() async {
    final response = await _dio.get('/Appointment/my');
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> approve(int appointmentId) async {
    await _dio.post('/Appointment/$appointmentId/approve');
  }

  Future<void> reject(int appointmentId) async {
    await _dio.post('/Appointment/$appointmentId/reject');
  }

  Future<void> complete(int appointmentId) async {
    await _dio.post('/Appointment/$appointmentId/complete', data: {});
  }

  Future<void> delete(int appointmentId) async {
    await _dio.delete('/Appointment/$appointmentId');
  }
}
