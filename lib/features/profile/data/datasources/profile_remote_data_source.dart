import 'dart:io';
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

  /// Returns the `data` map of another user's public profile.
  Future<Map<String, dynamic>> getUserProfile(String userId) async {
    final response = await _dio.get('/User/profile/$userId');
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> follow(String userId) async {
    await _dio.post('/User/$userId/follow');
  }

  Future<void> unfollow(String userId) async {
    await _dio.post('/User/$userId/unfollow');
  }

  /// Returns the raw users of one search page.
  Future<List<Map<String, dynamic>>> searchUsers(
    String query, {
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final response = await _dio.get(
      '/User/search',
      queryParameters: {
        'query': query,
        'pageNumber': pageNumber,
        'pageSize': pageSize,
      },
    );
    final body = response.data;
    final data = (body is Map ? body['data'] : null) as List? ?? [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> uploadProfilePhoto(File file) =>
      _uploadPhoto('/User/profile-photo', file);

  Future<void> uploadCoverPhoto(File file) =>
      _uploadPhoto('/User/cover-photo', file);

  Future<void> _uploadPhoto(String path, File file) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        file.path,
        filename: file.path.split('/').last,
      ),
    });
    await _dio.post(path, data: formData);
  }
}
