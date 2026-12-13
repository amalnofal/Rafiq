import 'package:rafiq/features/clinics/domain/entities/appointment_entity.dart';

class AppointmentModel extends AppointmentEntity {
  const AppointmentModel({
    required super.id,
    required super.petName,
    required super.date,
    required super.time,
    required super.status,
    required super.statusLabel,
    required super.visitReason,
    required super.petId,
    super.notes,
    super.clinicId,
    super.clinicName,
    super.clinicAddress,
    super.isPrivate,
    super.petType,
    super.breed,
    super.dateOfBirth,
    super.petImage,
    super.gender,
    super.phoneNumber,
    super.ownerName,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    String rawDate = json['date']?.toString() ?? '';
    if (rawDate.contains('T')) {
      rawDate = rawDate.split('T')[0];
    }

    String rawTime =
        json['startTime']?.toString() ??
        json['StartTime']?.toString() ??
        json['time']?.toString() ??
        '';
    if (rawTime.length >= 5) {
      rawTime = rawTime.substring(0, 5);
    }

    int? safeGender(dynamic val) {
      if (val == null) return null;
      if (val is int) return val;
      if (val is String) {
        final lower = val.toLowerCase().trim();
        if (lower == 'male') return 1;
        if (lower == 'female') return 0;
        return int.tryParse(val);
      }
      return null;
    }

    final statusLabel = json['statusLabel']?.toString();

    return AppointmentModel(
      id: json['appointmentId'] is int
          ? json['appointmentId']
          : int.tryParse(
                  json['appointmentId']?.toString() ??
                      json['id']?.toString() ??
                      '0',
                ) ??
                0,
      petName: json['petName']?.toString() ?? '',
      date: rawDate,
      time: rawTime,
      status: AppointmentStatus.fromLabel(statusLabel),
      statusLabel: statusLabel ?? 'Pending',
      visitReason: json['visitReason']?.toString() ?? '',
      notes: json['notes']?.toString(),
      clinicId: json['clinicId'] is int
          ? json['clinicId']
          : int.tryParse(json['clinicId']?.toString() ?? ''),
      clinicName: json['clinicName']?.toString(),
      clinicAddress: json['clinicAddress']?.toString(),
      isPrivate:
          json['isPrivate'] == true ||
          json['isPrivate'] == 1 ||
          json['isPrivate'] == 'true',

      petType: json['petType']?.toString(),
      breed: json['breed']?.toString(),
      dateOfBirth: json['dateOfBirth']?.toString(),
      petImage: json['petImage']?.toString(),
      petId: json['petId'] is int
          ? json['petId']
          : int.tryParse(json['petId']?.toString() ?? '0') ?? 0,
      gender: safeGender(json['gender']),

      phoneNumber: json['phoneNumber']?.toString() ?? json['phone']?.toString(),
      ownerName:
          json['ownerName']?.toString() ??
          json['userName']?.toString() ??
          json['clientName']?.toString(),
    );
  }
}
