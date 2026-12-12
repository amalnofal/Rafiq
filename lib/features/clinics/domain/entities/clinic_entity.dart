import 'package:equatable/equatable.dart';

class ClinicEntity extends Equatable {
  const ClinicEntity({
    required this.id,
    required this.name,
    required this.specialization,
    required this.address,
    required this.phone,
    required this.openingTime,
    required this.closingTime,
    required this.workingDays,
    this.description,
    this.imageUrl,
    this.doctorId,
    this.doctorName,
    this.doctorProfilePhotoUrl,
    this.doctorSpecialization,
    this.doctorSubSpecialization,
    this.averageRating = 0.0,
    this.totalReviews = 0,
    this.reviews = const [],
  });

  final int id;
  final String name;
  final String specialization;
  final String? description;
  final String address;
  final String phone;
  final String? imageUrl;

  final String openingTime;
  final String closingTime;

  /// Keys are English day names: Saturday ... Friday.
  final Map<String, bool> workingDays;

  final String? doctorId;
  final String? doctorName;
  final String? doctorProfilePhotoUrl;
  final String? doctorSpecialization;
  final String? doctorSubSpecialization;

  final double averageRating;
  final int totalReviews;
  final List<ReviewEntity> reviews;

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;

  @override
  List<Object?> get props => [
    id,
    name,
    specialization,
    description,
    address,
    phone,
    imageUrl,
    openingTime,
    closingTime,
    workingDays,
    doctorId,
    doctorName,
    doctorProfilePhotoUrl,
    doctorSpecialization,
    doctorSubSpecialization,
    averageRating,
    totalReviews,
    reviews,
  ];
}

class ReviewEntity extends Equatable {
  const ReviewEntity({
    required this.id,
    required this.reviewerId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.timeAgo,
    this.userImageUrl,
    this.isOwner = false,
  });

  final int id;
  final String reviewerId;
  final String userName;
  final String? userImageUrl;
  final double rating;
  final String comment;
  final String timeAgo;
  final bool isOwner;

  @override
  List<Object?> get props => [
    id,
    reviewerId,
    userName,
    userImageUrl,
    rating,
    comment,
    timeAgo,
    isOwner,
  ];
}
