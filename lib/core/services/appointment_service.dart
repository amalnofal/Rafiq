import 'dart:developer';
import 'package:dio/dio.dart';

class AppointmentService {
  final Dio _dio;

  AppointmentService(this._dio);

  Future<Response> addPrivateAppointment(Map<String, dynamic> data) async {
    try {
      final formData = FormData.fromMap(data);
      final response = await _dio.post('/Appointment/private', data: formData);
      return response;
    } on DioException catch (e) {
      log("❌ Backend Error Response: ${e.response?.data}");
      rethrow;
    } catch (e) {
      log("[AppointmentService]: Error adding private appointment - $e");
      rethrow;
    }
  }

  Future<Response> updateAppointment(
    int appointmentId,
    Map<String, dynamic> data,
  ) async {
    try {
      final formData = FormData.fromMap(data);
      final response = await _dio.put(
        '/Appointment/$appointmentId',
        data: formData,
      );
      return response;
    } on DioException catch (e) {
      log("❌ Backend Update Error: ${e.response?.data}");
      rethrow;
    } catch (e) {
      log("[AppointmentService]: Error updating appointment - $e");
      rethrow;
    }
  }

  Future<Response> getDoctorClinics() async {
    try {
      return await _dio.get('/Appointment/doctor/clinics');
    } catch (e) {
      log("[AppointmentService]: Error fetching clinics - $e");
      rethrow;
    }
  }

  Future<Response> addDoctorClinicAppointment(Map<String, dynamic> data) async {
    try {
      final formData = FormData.fromMap(data);
      return await _dio.post('/Appointment/clinic/doctor', data: formData);
    } catch (e) {
      log("[AppointmentService]: Error adding doctor clinic appointment - $e");
      rethrow;
    }
  }

  Future<Response> bookClinicAppointment(Map<String, dynamic> data) async {
    try {
      final formData = FormData.fromMap(data);
      final response = await _dio.post(
        '/Appointment/clinic/book',
        data: formData,
      );
      return response;
    } catch (e) {
      log("[AppointmentService]: Failed to book clinic appointment: $e");
      rethrow;
    }
  }

  Future<Response> getAvailableSlots(int clinicId, String date) async {
    try {
      return await _dio.get(
        '/Appointment/available-slots',
        queryParameters: {'clinicId': clinicId, 'date': date},
      );
    } catch (e) {
      log("[AppointmentService]: Error fetching available slots - $e");
      rethrow;
    }
  }

  Future<Response> approveAppointment(int appointmentId) async {
    try {
      final response = await _dio.post('/Appointment/$appointmentId/approve');
      return response;
    } catch (e) {
      log("[AppointmentService]: Error approving appointment - $e");
      rethrow;
    }
  }

}
