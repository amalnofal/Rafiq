import 'dart:io';

import 'package:dio/dio.dart';
import 'package:rafiq/features/clinics/data/models/clinic_model.dart';
import 'package:rafiq/features/clinics/domain/entities/clinic_input.dart';

class ClinicRemoteDataSource {
  ClinicRemoteDataSource(this._dio);

  final Dio _dio;

  static const pageSize = 50;

  /// Raw JSON items of the first page. The caller may cache them as they are.
  /// Note: for this API `skip` is the page number (starts at 1).
  Future<List<Map<String, dynamic>>> getAllClinics() async {
    final response = await _dio.get(
      '/Clinic/all',
      queryParameters: {'skip': 1, 'take': pageSize},
    );
    return _items(response.data);
  }

  Future<List<ClinicModel>> searchClinics(String keyword) async {
    final response = await _dio.get(
      '/Clinic/search',
      queryParameters: {'keyword': keyword, 'skip': 1, 'take': pageSize},
    );
    return _items(response.data).map(ClinicModel.fromJson).toList();
  }

  Future<ClinicModel> getClinicDetails(int clinicId) async {
    final response = await _dio.get('/Clinic/$clinicId');
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    return ClinicModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<ClinicModel> getClinicForEdit(int clinicId) async {
    final response = await _dio.get('/Clinic/edit-view/$clinicId');
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    return ClinicModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> addClinic(ClinicInput input) async {
    await _dio.post('/Clinic/add-clinic', data: _clinicForm(input));
  }

  Future<void> updateClinic(int clinicId, ClinicInput input) async {
    await _dio.put(
      '/Clinic/update-clinic/$clinicId',
      data: _clinicForm(input, id: clinicId),
    );
  }

  Future<void> uploadClinicPhoto(int clinicId, File photo) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        photo.path,
        filename: photo.path.split('/').last,
      ),
    });
    await _dio.post('/Clinic/$clinicId/photo', data: formData);
  }

  Future<void> deleteClinic(int clinicId) async {
    await _dio.delete('/Clinic/delete-clinic/$clinicId');
  }

  Future<void> addReview(int clinicId, int rating, String comment) async {
    await _dio.post(
      '/Review/add',
      data: FormData.fromMap({
        'ClinicID': clinicId,
        'Rating': rating,
        'ReviewText': comment,
      }),
    );
  }

  Future<void> updateReview(int reviewId, int rating, String comment) async {
    await _dio.put(
      '/Review/update/$reviewId',
      data: FormData.fromMap({'Rating': rating, 'ReviewText': comment}),
    );
  }

  Future<void> deleteReview(int reviewId) async {
    await _dio.delete('/Review/delete/$reviewId');
  }

  FormData _clinicForm(ClinicInput input, {int? id}) {
    final description = input.description;
    return FormData.fromMap({
      'id': ?id,
      'ClinicName': input.name,
      'Specialization': input.specialization,
      if (description != null && description.isNotEmpty)
        'Description': description,
      'Address': input.address,
      'PhoneNumber': input.phone,
      'OpeningTime': input.openingTime,
      'ClosingTime': input.closingTime,
      for (final day in input.workingDays.entries) day.key: day.value,
    });
  }

  List<Map<String, dynamic>> _items(dynamic body) {
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
