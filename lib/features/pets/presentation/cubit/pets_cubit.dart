import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/pets/data/datasources/pet_collar_links_local_data_source.dart';
import 'package:rafiq/features/pets/data/models/pet_list_parser.dart';
import 'package:rafiq/features/pets/data/models/pet_model.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';

part 'pets_state.dart';

/// My pets. There is no "my pets" endpoint: the list comes with the profile,
/// so this Cubit follows [ProfileCubit] and resets with it on logout.
class PetsCubit extends Cubit<PetsState> {
  PetsCubit(this._profileCubit, this._collarLinks)
    : super(const PetsState()) {
    _apply(_profileCubit.user);
    _subscription = _profileCubit.stream.listen((state) {
      final user = state.user;
      if (_sameSource(_lastUser, user)) return;
      _apply(user);
    });
  }

  final ProfileCubit _profileCubit;
  final PetCollarLinksLocalDataSource _collarLinks;
  late final StreamSubscription<ProfileState> _subscription;
  UserModel? _lastUser;

  /// Shows [collarId] on the pet (local only until Phase 7).
  void linkCollar(String petId, String collarId) =>
      _setCollar(petId, collarId);

  void unlinkCollar(String petId) => _setCollar(petId, '');

  void _setCollar(String petId, String collarId) {
    final pets = [
      for (final pet in state.pets)
        pet.id == petId ? pet.copyWith(collarId: collarId) : pet,
    ];
    emit(PetsState(pets: pets));
  }

  void _apply(UserModel? user) {
    _lastUser = user;
    final links = _collarLinks.read();
    final pets = [
      for (final pet in parsePets(
        petOwnerDetails: user?.petOwnerDetails,
        doctorDetails: user?.doctorDetails,
      ))
        links.containsKey(pet.id) ? pet.copyWith(collarId: links[pet.id]) : pet,
    ];
    emit(PetsState(pets: pets));
  }

  /// The pets only change when the profile response carries new details.
  bool _sameSource(UserModel? a, UserModel? b) =>
      a != null &&
      b != null &&
      identical(a.petOwnerDetails, b.petOwnerDetails) &&
      identical(a.doctorDetails, b.doctorDetails);

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
