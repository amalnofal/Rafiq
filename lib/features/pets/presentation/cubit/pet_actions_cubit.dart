import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/pets/domain/entities/pet_entity.dart';
import 'package:rafiq/features/pets/domain/entities/pet_input.dart';
import 'package:rafiq/features/pets/domain/repositories/pet_repository.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';

part 'pet_actions_state.dart';

/// Add, edit and delete a pet. The pets list itself still comes from the
/// profile, so after every change we reload the profile.
class PetActionsCubit extends Cubit<PetActionsState> {
  PetActionsCubit(this._repository, this._profileCubit)
    : super(const PetActionsState());

  final PetRepository _repository;
  final ProfileCubit _profileCubit;

  /// Loads the full pet data for the edit form. Returns null on failure.
  Future<PetEntity?> loadForEdit(String petId) async {
    try {
      return await _repository.getPetForEdit(petId);
    } catch (_) {
      return null;
    }
  }

  /// Adds a pet, or edits it when [petId] is given. A picked [photo] is
  /// uploaded after the pet is saved.
  Future<PetSaveResult> save(
    PetInput input, {
    String? petId,
    File? photo,
  }) async {
    if (state.isBusy) return const PetSaveResult(saved: false);
    emit(const PetActionsState(isBusy: true));

    String? id = petId;
    try {
      if (petId == null) {
        id = await _repository.addPet(input);
      } else {
        await _repository.updatePet(petId, input);
      }
    } catch (e) {
      emit(const PetActionsState());
      return PetSaveResult(saved: false, errorKey: _errorKey(e));
    }

    // The pet is saved from here on, so a photo failure is only a warning.
    String? photoError;
    if (photo != null) {
      try {
        if (id == null) throw const UnknownFailure('no pet id');
        await _repository.uploadPhoto(id, photo);
      } catch (_) {
        photoError = 'imageUpdateFailed';
      }
    }

    await _profileCubit.refresh();
    emit(const PetActionsState());
    return PetSaveResult(saved: true, errorKey: photoError);
  }

  /// Changes the photo of a pet. Returns null on success, or an error key.
  Future<String?> changePhoto(String petId, File photo) async {
    try {
      await _repository.uploadPhoto(petId, photo);
    } catch (e) {
      return e is BadRequestFailure ? 'imageUpdateFailed' : _errorKey(e);
    }
    await _profileCubit.refresh();
    return null;
  }

  /// Deletes a pet. Returns null on success, or an error key.
  Future<String?> delete(String petId) async {
    if (state.isBusy) return 'unexpectedError';
    emit(const PetActionsState(isBusy: true));
    try {
      await _repository.deletePet(petId);
    } catch (e) {
      emit(const PetActionsState());
      return _errorKey(e);
    }
    await _profileCubit.refresh();
    emit(const PetActionsState());
    return null;
  }

  String _errorKey(Object e) => switch (e) {
    NetworkFailure() => 'connectionError',
    UnauthorizedFailure() => 'sessionExpired',
    ServerFailure() => 'serverError',
    _ => 'unexpectedError',
  };

  // Ignore emits after the cubit is closed.
  @override
  void emit(PetActionsState state) {
    if (!isClosed) super.emit(state);
  }
}
