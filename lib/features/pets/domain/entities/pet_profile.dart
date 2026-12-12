import 'package:rafiq/features/pets/domain/entities/pet_entity.dart';
import 'package:rafiq/features/pets/domain/entities/pet_visit.dart';

/// The full pet profile: the pet, its medical records and its next visits.
class PetProfile {
  const PetProfile({
    required this.pet,
    required this.medicalRecords,
    required this.upcomingAppointments,
  });

  final PetEntity pet;
  final List<PetVisit> medicalRecords;
  final List<PetVisit> upcomingAppointments;
}
