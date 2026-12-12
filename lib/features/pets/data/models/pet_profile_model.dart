import 'package:rafiq/features/pets/data/models/pet_model.dart';
import 'package:rafiq/features/pets/domain/entities/pet_profile.dart';
import 'package:rafiq/features/pets/domain/entities/pet_visit.dart';

class PetVisitModel extends PetVisit {
  const PetVisitModel({
    required super.visitReason,
    required super.date,
    required super.time,
  });

  factory PetVisitModel.fromJson(Map<String, dynamic> json) {
    return PetVisitModel(
      visitReason: json['visitReason']?.toString() ?? '',
      date: json['date']?.toString() ?? '',
      time: (json['startTime'] ?? json['time'])?.toString() ?? '',
    );
  }
}

class PetProfileModel extends PetProfile {
  const PetProfileModel({
    required super.pet,
    required super.medicalRecords,
    required super.upcomingAppointments,
  });

  factory PetProfileModel.fromJson(Map<String, dynamic> json) {
    List<PetVisit> visits(dynamic list) => [
      if (list is List)
        for (final item in list)
          if (item is Map)
            PetVisitModel.fromJson(Map<String, dynamic>.from(item)),
    ];

    return PetProfileModel(
      pet: PetModel.fromJson(json),
      medicalRecords: visits(json['medicalRecord']),
      upcomingAppointments: visits(json['upcomingAppointments']),
    );
  }
}
