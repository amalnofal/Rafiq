import 'package:rafiq/core/enums/post_category.dart';

enum UserType { petOwner, vet, admin }

class UserEntity {
  const UserEntity({
    this.id = '',
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    required this.role,
    this.gender,
    this.birthDate,
    this.specialization,
    this.subSpecialization,
    this.vetLicenseUrl,
    this.frontNationalIdUrl,
    this.backNationalIdUrl,
    this.isVerified = false,
    this.isFollowing = false,
    this.photoUrl,
    this.coverUrl,
    this.joinedAt,
    this.postsCount = 0,
    this.followersCount = 0,
    this.followingCount = 0,
    this.interests = const [],
    this.publicPetView = true,
    this.receiveChatFromOtherUsers = true,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final UserType role;
  final int? gender;
  final DateTime? birthDate;
  final String? specialization;
  final String? subSpecialization;
  final String? vetLicenseUrl;
  final String? frontNationalIdUrl;
  final String? backNationalIdUrl;
  final bool isVerified;
  final bool isFollowing;
  final String? photoUrl;
  final String? coverUrl;
  final DateTime? joinedAt;
  final int postsCount;
  final int followersCount;
  final int followingCount;
  final List<PostCategory> interests;
  final bool publicPetView;
  final bool receiveChatFromOtherUsers;

  String get fullName => '$firstName $lastName';
}