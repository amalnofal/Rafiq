import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';

class UserService {
  final Dio _dio;

  UserService(this._dio);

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
}
