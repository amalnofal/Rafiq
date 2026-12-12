import 'dart:io';

import 'package:dio/dio.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/pets/data/datasources/pet_remote_data_source.dart';
import 'package:rafiq/features/pets/domain/entities/pet_entity.dart';
import 'package:rafiq/features/pets/domain/entities/pet_input.dart';
import 'package:rafiq/features/pets/domain/repositories/pet_repository.dart';
import 'package:rafiq/features/pets/domain/entities/pet_profile.dart';

class PetRepositoryImpl implements PetRepository {
  PetRepositoryImpl(this._remote);

  final PetRemoteDataSource _remote;

  @override
  Future<PetEntity> getPetForEdit(String petId) =>
      _guard(() => _remote.getPetForEdit(petId));

  @override
  Future<PetProfile> getPetProfile(String petId) =>
      _guard(() => _remote.getPetProfile(petId));

  @override
  Future<String?> addPet(PetInput input) => _guard(() => _remote.addPet(input));

  @override
  Future<void> updatePet(String petId, PetInput input) =>
      _guard(() => _remote.updatePet(petId, input));

  @override
  Future<void> uploadPhoto(String petId, File photo) =>
      _guard(() => _remote.uploadPhoto(petId, photo));

  @override
  Future<void> deletePet(String petId) {
    final id = int.tryParse(petId.trim());
    if (id == null) throw const BadRequestFailure('invalid pet id');
    return _guard(() => _remote.deletePet(id));
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}
