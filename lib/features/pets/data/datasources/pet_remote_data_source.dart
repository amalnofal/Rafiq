import 'dart:io';

import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:rafiq/features/pets/data/models/pet_model.dart';
import 'package:rafiq/features/pets/domain/entities/pet_input.dart';
import 'package:rafiq/features/pets/data/models/pet_profile_model.dart';

class PetRemoteDataSource {
  PetRemoteDataSource(this._dio);

  final Dio _dio;

  Future<PetModel> getPetForEdit(String petId) async {
    final response = await _dio.get('/Pet/edit-view/$petId');
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    return PetModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<PetProfileModel> getPetProfile(String petId) async {
    final response = await _dio.get('/Pet/$petId/profile');
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    return PetProfileModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  /// Returns the new pet id.
  Future<String?> addPet(PetInput input) async {
    final response = await _dio.post('/Pet/add-pet', data: _form(input));
    final body = response.data;
    return body is Map ? body['data']?.toString() : null;
  }

  Future<void> updatePet(String petId, PetInput input) async {
    await _dio.put('/Pet/update-pet/$petId', data: _form(input));
  }

  Future<void> uploadPhoto(String petId, File photo) async {
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        photo.path,
        filename: photo.path.split('/').last,
      ),
    });
    await _dio.post('/Pet/$petId/photo', data: formData);
  }

  Future<void> deletePet(int petId) async {
    await _dio.delete('/Pet/delete-pet/$petId');
  }

  FormData _form(PetInput input) => FormData.fromMap({
    'petName': input.name,
    'type': input.type,
    'gender': input.gender,
    'breed': input.breed,
    'dateOfBirth': DateFormat('yyyy-MM-dd').format(input.dob),
    'weight': input.weight,
    'color': input.color,
  });
}
