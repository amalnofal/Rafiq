import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';

class UserService {
  final Dio _dio;

  UserService(this._dio);

  // ==========================================
  // Fetch any other user by ID
  // ==========================================
  Future<Response> getUserProfileById(String userId) async {
    try {
      final response = await _dio.get('/User/profile/$userId');
      log("[UserService]: fetched profile of user $userId.");
      return response;
    } catch (e) {
      log("[UserService]: failed to fetch user $userId: $e");
      rethrow;
    }
  }

  // ==========================================
  // Upload profile photo
  // ==========================================
  Future<void> uploadProfilePhoto(File file) async {
    try {
      String fileName = file.path.split('/').last;

      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(file.path, filename: fileName),
      });

      await _dio.post('/User/profile-photo', data: formData);
      log("[UserService]: profile photo uploaded.");
    } catch (e) {
      log("[UserService]: profile photo upload failed: $e");
      rethrow;
    }
  }

  // ==========================================
  // Upload cover photo
  // ==========================================
  Future<void> uploadCoverPhoto(File file) async {
    try {
      String fileName = file.path.split('/').last;

      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(file.path, filename: fileName),
      });

      await _dio.post('/User/cover-photo', data: formData);
      log("[UserService]: cover photo uploaded.");
    } catch (e) {
      log("[UserService]: cover photo upload failed: $e");
      rethrow;
    }
  }

  // ==========================================
  // Follow a user
  // ==========================================
  Future<Response> followUser(String userId) async {
    try {
      final response = await _dio.post('/User/$userId/follow');
      log("[UserService]: followed user $userId.");
      return response;
    } catch (e) {
      log("[UserService]: follow failed: $e");
      rethrow;
    }
  }

  // ==========================================
  // Unfollow a user
  // ==========================================
  Future<Response> unfollowUser(String userId) async {
    try {
      final response = await _dio.post('/User/$userId/unfollow');
      log("[UserService]: unfollowed user $userId.");
      return response;
    } catch (e) {
      log("[UserService]: unfollow failed: $e");
      rethrow;
    }
  }

  // ==========================================
  // Search users
  // ==========================================
  Future<Response> searchUsers(
    String query, {
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        '/User/search',
        queryParameters: {
          'query': query,
          'pageNumber': pageNumber,
          'pageSize': pageSize,
        },
      );
      log("[UserService]: searched for '$query'.");
      return response;
    } catch (e) {
      log("[UserService]: user search failed: $e");
      rethrow;
    }
  }

  // ==========================================
  // Fetch the basic account data for editing
  // ==========================================
  Future<Response> getProfileForEdit() async {
    try {
      final response = await _dio.get('/User/profile-phone-email-name');
      log("[UserService]: fetched edit data.");
      return response;
    } catch (e) {
      log("[UserService]: failed to fetch edit data: $e");
      rethrow;
    }
  }

  Future<void> updateName({
    required String firstName,
    required String lastName,
  }) async {
    await _dio.put(
      '/User/update-name',
      data: {"firstName": firstName, "lastName": lastName},
    );
  }

  Future<void> updateEmail({required String newEmail}) async {
    await _dio.put('/User/update-email', data: {"newEmail": newEmail});
  }

  Future<void> updatePhone({required String newPhoneNumber}) async {
    await _dio.put(
      '/User/change-phone-number',
      data: {"newPhoneNumber": newPhoneNumber},
    );
  }

  Future<Response> deletePhone() async {
    return await _dio.delete('/User/delete-phone-number');
  }
}
