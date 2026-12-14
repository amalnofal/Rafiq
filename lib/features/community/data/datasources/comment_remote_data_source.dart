import 'package:dio/dio.dart';

class CommentRemoteDataSource {
  CommentRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> getComments(
    String postId, {
    required int page,
    required int pageSize,
  }) async {
    final response = await _dio.get(
      '/Post/$postId/comments',
      queryParameters: {'pageNumber': page, 'pageSize': pageSize},
    );
    final body = response.data;
    final data = body is Map ? body['data'] : null;
    if (data is! List) return const [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  /// Returns the created comment, or null if the server did not send it back.
  Future<Map<String, dynamic>?> addComment(String postId, String text) async {
    final response = await _dio.post(
      '/Post/$postId/comments',
      data: {'commentText': text},
    );
    final body = response.data;
    final data = body is Map ? body['data'] : null;
    return data is Map ? Map<String, dynamic>.from(data) : null;
  }

  Future<void> editComment(String commentId, String text) async {
    await _dio.put('/Post/comment/$commentId', data: {'commentText': text});
  }

  Future<void> deleteComment(String commentId) async {
    await _dio.delete('/Post/comment/$commentId');
  }
}
