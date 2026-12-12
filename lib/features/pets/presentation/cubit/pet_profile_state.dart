part of 'pet_profile_cubit.dart';

class PetProfileState extends Equatable {
  const PetProfileState({
    this.petId,
    this.profile,
    this.isLoading = false,
    this.errorKey,
  });

  /// The pet this state belongs to.
  final String? petId;
  final PetProfile? profile;
  final bool isLoading;

  /// Set when the last load failed and there is nothing to show.
  final String? errorKey;

  @override
  List<Object?> get props => [petId, profile, isLoading, errorKey];
}
