import 'package:dio/dio.dart';

class ProfileRemoteDataSource {
  ProfileRemoteDataSource(this._dio);

  final Dio _dio;

  static const _myProfilePath = '/User/my-profile';

  /// Returns the `data` map of the logged-in user's profile.
  Future<Map<String, dynamic>> getMyProfile() async {
    final response = await _dio.get(_myProfilePath);
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    return Map<String, dynamic>.from(data as Map);
  }
}