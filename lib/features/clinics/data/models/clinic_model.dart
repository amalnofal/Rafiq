import 'package:rafiq/features/clinics/domain/entities/clinic_entity.dart';

class ClinicModel extends ClinicEntity {
  const ClinicModel({
    required super.id,
    required super.name,
    required super.specialization,
    required super.address,
    required super.phone,
    required super.openingTime,
    required super.closingTime,
    required super.workingDays,
    super.description,
    super.imageUrl,
    super.doctorId,
    super.doctorName,
    super.doctorProfilePhotoUrl,
    super.doctorSpecialization,
    super.doctorSubSpecialization,
    super.averageRating,
    super.totalReviews,
    super.reviews,
  });

  factory ClinicModel.fromJson(Map<String, dynamic> json) {
    return ClinicModel(
      id: json['clinicId'] is int
          ? json['clinicId']
          : json['clinicID'] is int
          ? json['clinicID']
          : json['ClinicId'] is int
          ? json['ClinicId']
          : json['id'] is int
          ? json['id']
          : int.tryParse(
                  json['clinicId']?.toString() ??
                      json['clinicID']?.toString() ??
                      json['ClinicId']?.toString() ??
                      json['id']?.toString() ??
                      '0',
                ) ??
                0,
      name: json['clinicName']?.toString() ?? json['name']?.toString() ?? '',
      specialization: json['specialization']?.toString() ?? '',
      description: json['description']?.toString(),
      address:
          json['address']?.toString() ??
          json['clinicAddress']?.toString() ??
          '',
      phone:
          json['phoneNumber']?.toString() ??
          json['clinicPhoneNumber']?.toString() ??
          '',
      openingTime: json['openingTime']?.toString() ?? '',
      closingTime: json['closingTime']?.toString() ?? '',
      workingDays: {
        'Saturday': json['saturday'] == true || json['saturday'] == 'true',
        'Sunday': json['sunday'] == true || json['sunday'] == 'true',
        'Monday': json['monday'] == true || json['monday'] == 'true',
        'Tuesday': json['tuesday'] == true || json['tuesday'] == 'true',
        'Wednesday': json['wednesday'] == true || json['wednesday'] == 'true',
        'Thursday': json['thursday'] == true || json['thursday'] == 'true',
        'Friday': json['friday'] == true || json['friday'] == 'true',
      },
      imageUrl:
          json['clinicPhotoURL']?.toString() ?? json['imageUrl']?.toString(),

      doctorId: json['doctorID']?.toString() ?? json['doctorId']?.toString(),
      doctorName: json['doctorName']?.toString(),
      doctorProfilePhotoUrl: json['doctorProfilePhotoURL']?.toString(),
      doctorSpecialization: json['doctorSpecialization']?.toString(),
      doctorSubSpecialization: json['doctorSubSpecialization']?.toString(),

      averageRating:
          double.tryParse(json['averageRating']?.toString() ?? '0') ?? 0.0,
      totalReviews:
          int.tryParse(
            json['totalReviews']?.toString() ??
                json['totalRating']?.toString() ??
                '0',
          ) ??
          0,

      reviews:
          (json['reviews'] as List?)
              ?.map((e) => ReviewModel.fromJson(e))
              .toList() ??
          [],
    );
  }

  /// Body for add/update clinic requests (not a cache format).
  Map<String, dynamic> toRequestJson() {
    return {
      if (id != 0) 'id': id,
      'ClinicName': name,
      'Specialization': specialization,
      if (description != null && description!.isNotEmpty)
        'Description': description,
      'Address': address,
      'PhoneNumber': phone,
      'OpeningTime': openingTime,
      'ClosingTime': closingTime,
      'Saturday': workingDays['Saturday'],
      'Sunday': workingDays['Sunday'],
      'Monday': workingDays['Monday'],
      'Tuesday': workingDays['Tuesday'],
      'Wednesday': workingDays['Wednesday'],
      'Thursday': workingDays['Thursday'],
      'Friday': workingDays['Friday'],
    };
  }
}

class ReviewModel extends ReviewEntity {
  const ReviewModel({
    required super.id,
    required super.reviewerId,
    required super.userName,
    required super.rating,
    required super.comment,
    required super.timeAgo,
    super.userImageUrl,
    super.isOwner,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: json['reviewID'] is int
          ? json['reviewID']
          : int.tryParse(
                  json['reviewID']?.toString() ?? json['id']?.toString() ?? '0',
                ) ??
                0,
      reviewerId:
          json['userID']?.toString() ?? json['reviewerId']?.toString() ?? '',
      userName: json['userName']?.toString() ?? 'Rafiq User',
      userImageUrl:
          json['userProfilePhotoURL']?.toString() ??
          json['userImageUrl']?.toString(),
      rating: double.tryParse(json['rating']?.toString() ?? '0') ?? 0.0,
      comment:
          json['reviewText']?.toString() ?? json['comment']?.toString() ?? '',
      timeAgo:
          json['createdAt']?.toString() ?? json['timeAgo']?.toString() ?? '',
      isOwner: json['isOwner'] == true || json['isOwner'] == 'true',
    );
  }
}
