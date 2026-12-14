import 'dart:io';

import 'package:dio/dio.dart';

class PostRemoteDataSource {
  PostRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> getFeed({
    required int page,
    required int pageSize,
  }) async {
    final response = await _dio.get(
      '/Post/feed',
      queryParameters: {'pageNumber': page, 'pageSize': pageSize},
    );
    return _asList(response.data);
  }

  /// Returns the created post, or null if the server did not send it back.
  Future<Map<String, dynamic>?> createPost({
    required String text,
    required Map<String, bool> categoryFlags,
    required List<File> mediaFiles,
  }) async {
    final formData = FormData.fromMap({
      if (text.isNotEmpty) 'ContentText': text,
      ...categoryFlags,
    });
    await _addFiles(formData, 'MediaFiles', mediaFiles);

    final response = await _dio.post('/Post/create', data: formData);
    return _asMap(response.data);
  }

  Future<void> updatePost({
    required String postId,
    required String text,
    required Map<String, bool> categoryFlags,
    required List<File> newMediaFiles,
    required List<int> mediaIdsToRemove,
  }) async {
    final formData = FormData.fromMap({
      if (text.isNotEmpty) 'ContentText': text,
      ...categoryFlags,
    });
    for (final id in mediaIdsToRemove) {
      formData.fields.add(MapEntry('MediaIdsToRemove', id.toString()));
    }
    await _addFiles(formData, 'NewMediaFiles', newMediaFiles);

    await _dio.put('/Post/update/$postId', data: formData);
  }

  Future<void> deletePost(String postId) async {
    await _dio.delete('/Post/delete/$postId');
  }

  Future<void> likePost(String postId) async {
    await _dio.post('/Post/$postId/like');
  }

  Future<void> unlikePost(String postId) async {
    await _dio.delete('/Post/$postId/like');
  }

  Future<Map<String, dynamic>> getPostDetails(String postId) async {
    final response = await _dio.get('/Post/$postId');
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> _addFiles(
    FormData formData,
    String field,
    List<File> files,
  ) async {
    for (final file in files) {
      formData.files.add(
        MapEntry(
          field,
          await MultipartFile.fromFile(
            file.path,
            filename: file.path.split('/').last,
          ),
        ),
      );
    }
  }

  List<Map<String, dynamic>> _asList(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! List) return const [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  /// The `data` object of a response, or null when it is not an object.
  Map<String, dynamic>? _asMap(dynamic body) {
    final data = body is Map ? body['data'] : null;
    return data is Map ? Map<String, dynamic>.from(data) : null;
  }
}
