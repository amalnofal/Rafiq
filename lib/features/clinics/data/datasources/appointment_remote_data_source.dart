import 'package:dio/dio.dart';
import 'package:rafiq/features/clinics/domain/entities/appointment_input.dart';

class AppointmentRemoteDataSource {
  AppointmentRemoteDataSource(this._dio);

  final Dio _dio;

  /// Raw JSON items, so the caller can cache them as they are.
  Future<List<Map<String, dynamic>>> getMyAppointments() async {
    final response = await _dio.get('/Appointment/my');
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> approve(int appointmentId) async {
    await _dio.post('/Appointment/$appointmentId/approve');
  }

  Future<void> reject(int appointmentId) async {
    await _dio.post('/Appointment/$appointmentId/reject');
  }

  Future<void> complete(int appointmentId) async {
    await _dio.post('/Appointment/$appointmentId/complete', data: {});
  }

  Future<void> delete(int appointmentId) async {
    await _dio.delete('/Appointment/$appointmentId');
  }

  Future<void> addPrivateAppointment(AppointmentInput input) async {
    await _dio.post('/Appointment/private', data: _form(input));
  }

  Future<void> addDoctorClinicAppointment(AppointmentInput input) async {
    await _dio.post('/Appointment/clinic/doctor', data: _form(input));
  }

  /// Returns the id of the new appointment, when the response has one.
  Future<int?> bookClinicAppointment(AppointmentInput input) async {
    final response = await _dio.post(
      '/Appointment/clinic/book',
      data: _form(input),
    );
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    if (data is! Map) return null;
    return int.tryParse((data['appointmentId'] ?? data['id']).toString());
  }

  Future<void> updateAppointment(
    int appointmentId,
    AppointmentInput input,
  ) async {
    await _dio.put('/Appointment/$appointmentId', data: _form(input));
  }

  Future<List<String>> getAvailableSlots(int clinicId, String date) async {
    final response = await _dio.get(
      '/Appointment/available-slots',
      queryParameters: {'clinicId': clinicId, 'date': date},
    );
    final body = response.data;
    final data = (body is Map && body.containsKey('data')) ? body['data'] : body;
    if (data is! List) return const [];
    return data
        .map((e) => e is Map && e.containsKey('startTime')
            ? e['startTime'].toString()
            : e.toString())
        .toList();
  }

  FormData _form(AppointmentInput input) {
    final notes = input.notes;
    final phone = input.phoneNumber;
    return FormData.fromMap({
      'VisitReason': input.visitReason,
      'Date': input.date,
      'StartTime': input.startTime,
      'DurationInMinutes': input.durationInMinutes,
      if (notes != null && notes.isNotEmpty) 'Notes': notes,
      if (input.petId != null) 'PetId': input.petId,
      if (input.clinicId != null) 'ClinicId': input.clinicId,
      if (phone != null && phone.isNotEmpty) 'PhoneNumber': phone,
    });
  }
}
