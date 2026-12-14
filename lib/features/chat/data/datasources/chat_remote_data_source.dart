import 'package:dio/dio.dart';

class ChatRemoteDataSource {
  ChatRemoteDataSource(this._dio);

  static const messagesPageSize = 20;

  final Dio _dio;

  Future<List<Map<String, dynamic>>> getConversations() async {
    final response = await _dio.get('/Chat/conversations');
    return _asList(response.data);
  }

  Future<List<Map<String, dynamic>>> getMessages(
    String otherUserId, {
    int limit = messagesPageSize,
  }) async {
    final response = await _dio.get(
      '/Chat/$otherUserId/messages',
      queryParameters: {'limit': limit},
    );
    return _asList(response.data);
  }

  Future<bool> isUserOnline(String userId) async {
    final response = await _dio.get('/Chat/online/$userId');
    final body = response.data;
    final data = body is Map ? body['data'] : null;
    return data is Map && data['isOnline'] == true;
  }

  List<Map<String, dynamic>> _asList(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! List) return const [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
}
