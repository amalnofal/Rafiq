import 'dart:io';

import 'package:rafiq/features/pets/domain/entities/pet_entity.dart';
import 'package:rafiq/features/pets/domain/entities/pet_input.dart';
import 'package:rafiq/features/pets/domain/entities/pet_profile.dart';

/// Pet operations. Every method throws a [Failure] on error.
abstract class PetRepository {
  Future<PetEntity> getPetForEdit(String petId);

  Future<PetProfile> getPetProfile(String petId);

  /// Returns the id of the new pet, or null if the server sent none.
  Future<String?> addPet(PetInput input);

  Future<void> updatePet(String petId, PetInput input);

  Future<void> uploadPhoto(String petId, File photo);

  Future<void> deletePet(String petId);
}
