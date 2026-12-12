import 'package:rafiq/features/pets/data/models/pet_model.dart';

/// Reads the pets out of the profile response. Owners keep them in
/// `petOwnerDetails`, vets may have some in `doctorDetails`. The newest pet
/// comes last in the response, so the list is reversed.
List<PetModel> parsePets({
  Map<String, dynamic>? petOwnerDetails,
  Map<String, dynamic>? doctorDetails,
}) {
  final raw = petOwnerDetails?['pets'] ?? doctorDetails?['pets'];
  if (raw is! List) return const [];
  return [
    for (final pet in raw.reversed)
      if (pet is Map) PetModel.fromJson(Map<String, dynamic>.from(pet)),
  ];
}
