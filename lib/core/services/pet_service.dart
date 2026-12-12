import 'dart:developer';
import 'package:dio/dio.dart';

/// Only the pet profile call is left here. It moves to the pets feature in the
/// next slice.
class PetService {
  final Dio _dio;

  PetService(this._dio);

  Future<Response> getPetProfile(String petId) async {
    try {
      return await _dio.get('/Pet/$petId/profile');
    } catch (e) {
      log("[PetService]: loading the pet profile failed: $e");
      rethrow;
    }
  }
}
