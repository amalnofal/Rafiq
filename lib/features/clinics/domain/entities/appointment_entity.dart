import 'package:equatable/equatable.dart';

enum AppointmentStatus {
  pending,
  confirmed,
  completed,
  cancelled,

  /// A status this app does not know. The server label is kept for display.
  unknown;

  /// Reads the status label sent by the server (case does not matter).
  static AppointmentStatus fromLabel(String? label) =>
      switch (label?.toLowerCase().trim()) {
        'pending' || 'pendingapproval' || null || '' => pending,
        'confirmed' => confirmed,
        'completed' || 'complete' => completed,
        'cancelled' || 'canceled' => cancelled,
        _ => unknown,
      };

  /// Still waiting for the doctor.
  bool get isPending => this == pending;

  /// Nothing more can be done with it.
  bool get isFinished => this == completed || this == cancelled;
}

class AppointmentEntity extends Equatable {
  const AppointmentEntity({
    required this.id,
    required this.petName,
    required this.date,
    required this.time,
    required this.status,
    required this.statusLabel,
    required this.visitReason,
    required this.petId,
    this.notes,
    this.clinicId,
    this.clinicName,
    this.clinicAddress,
    this.isPrivate = false,
    this.petType,
    this.breed,
    this.dateOfBirth,
    this.petImage,
    this.gender,
    this.phoneNumber,
    this.ownerName,
  });

  final int id;
  final String petName;

  /// "yyyy-MM-dd"
  final String date;

  /// "HH:mm"
  final String time;
  final AppointmentStatus status;

  /// The status text from the server, shown when the status is unknown.
  final String statusLabel;
  final String visitReason;
  final String? notes;
  final int? clinicId;
  final String? clinicName;
  final String? clinicAddress;
  final bool isPrivate;
  final String? petType;
  final String? breed;
  final String? dateOfBirth;
  final String? petImage;
  final int petId;
  final int? gender;
  final String? phoneNumber;
  final String? ownerName;

  @override
  List<Object?> get props => [
    id,
    petName,
    date,
    time,
    status,
    statusLabel,
    visitReason,
    notes,
    clinicId,
    clinicName,
    clinicAddress,
    isPrivate,
    petType,
    breed,
    dateOfBirth,
    petImage,
    petId,
    gender,
    phoneNumber,
    ownerName,
  ];
}
