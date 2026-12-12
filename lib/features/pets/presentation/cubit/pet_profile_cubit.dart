import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/pets/domain/entities/pet_profile.dart';
import 'package:rafiq/features/pets/domain/repositories/pet_repository.dart';

part 'pet_profile_state.dart';

/// Loads the profile (records and appointments) of one pet at a time.
class PetProfileCubit extends Cubit<PetProfileState> {
  PetProfileCubit(this._repository) : super(const PetProfileState());

  final PetRepository _repository;

  /// Loads the profile of [petId]. When we already show this pet, the old
  /// data stays on screen while it reloads, and a failure keeps it.
  Future<void> load(String petId) async {
    final hasContent = state.petId == petId && state.profile != null;
    if (hasContent) {
      emit(PetProfileState(petId: petId, profile: state.profile, isLoading: true));
    } else {
      emit(PetProfileState(petId: petId, isLoading: true));
    }

    try {
      final profile = await _repository.getPetProfile(petId);
      if (state.petId != petId) return; // another pet was selected meanwhile
      emit(PetProfileState(petId: petId, profile: profile));
    } catch (e) {
      if (state.petId != petId) return;
      emit(
        PetProfileState(
          petId: petId,
          profile: hasContent ? state.profile : null,
          errorKey: hasContent ? null : _errorKey(e),
        ),
      );
    }
  }

  String _errorKey(Object e) => switch (e) {
    NetworkFailure() => 'connectionError',
    UnauthorizedFailure() => 'sessionExpired',
    ServerFailure() => 'serverError',
    _ => 'unexpectedError',
  };

  // Ignore emits after the cubit is closed.
  @override
  void emit(PetProfileState state) {
    if (!isClosed) super.emit(state);
  }
}
