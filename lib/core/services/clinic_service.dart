import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';

class ClinicService {
  final Dio _dio;

  ClinicService(this._dio);

  Future<Response> addClinic(Map<String, dynamic> data) async {
    try {
      FormData formData = FormData.fromMap(data);
      final response = await _dio.post('/Clinic/add-clinic', data: formData);
      log("[ClinicService]: تم إضافة العيادة بنجاح.");
      return response;
    } catch (e) {
      log("[ClinicService]: فشل إضافة العيادة: $e");
      rethrow;
    }
  }

  Future<Response> getClinicForEdit(String id) async {
    try {
      final response = await _dio.get('/Clinic/edit-view/$id');
      log("[ClinicService]: تم جلب بيانات العيادة للتعديل بنجاح.");
      return response;
    } catch (e) {
      log("[ClinicService]: فشل جلب بيانات العيادة: $e");
      rethrow;
    }
  }

  Future<Response> updateClinic(String id, Map<String, dynamic> data) async {
    try {
      FormData formData = FormData.fromMap(data);
      final response = await _dio.put(
        '/Clinic/update-clinic/$id',
        data: formData,
      );
      log("[ClinicService]: تم تعديل العيادة بنجاح.");
      return response;
    } catch (e) {
      log("[ClinicService]: فشل تعديل العيادة: $e");
      rethrow;
    }
  }

  Future<void> uploadClinicPhoto(String clinicId, File file) async {
    try {
      String fileName = file.path.split('/').last;
      FormData formData = FormData.fromMap({
        "file": await MultipartFile.fromFile(file.path, filename: fileName),
      });
      await _dio.post('/Clinic/$clinicId/photo', data: formData);
      log("[ClinicService]: تم رفع صورة العيادة بنجاح.");
    } catch (e) {
      log("[ClinicService]: فشل رفع صورة العيادة: $e");
      rethrow;
    }
  }

  Future<Response> deleteClinic(String id) async {
    try {
      final response = await _dio.delete('/Clinic/delete-clinic/$id');
      return response;
    } on DioException catch (e) {
      log("❌ [ClinicService] Delete Error Body: ${e.response?.data}");
      rethrow;
    } catch (e) {
      log("[ClinicService]: فشل حذف العيادة: $e");
      rethrow;
    }
  }

  Future<Response> addReview(Map<String, dynamic> data) async {
    try {
      FormData formData = FormData.fromMap(data);

      final response = await _dio.post('/Review/add', data: formData);
      log("[ClinicService]: تم إرسال التقييم بنجاح.");
      return response;
    } catch (e) {
      log("[ClinicService]: فشل إرسال التقييم: $e");
      rethrow;
    }
  }

  Future<Response> updateReview(int reviewId, Map<String, dynamic> data) async {
    try {
      FormData formData = FormData.fromMap(data);
      final response = await _dio.put(
        '/Review/update/$reviewId',
        data: formData,
      );
      return response;
    } catch (e) {
      log("[ClinicService]: فشل تعديل التقييم: $e");
      rethrow;
    }
  }

  Future<Response> deleteReview(int reviewId) async {
    try {
      final response = await _dio.delete('/Review/delete/$reviewId');
      return response;
    } catch (e) {
      log("[ClinicService]: فشل حذف التقييم: $e");
      rethrow;
    }
  }

}
