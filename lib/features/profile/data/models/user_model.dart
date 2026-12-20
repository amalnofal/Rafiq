import 'package:rafiq/core/enums/post_category.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/profile/domain/entities/user_entity.dart';
export 'package:rafiq/features/profile/domain/entities/user_entity.dart'
    show UserType;

class UserModel extends UserEntity {
  final Map<String, dynamic>? petOwnerDetails;
  final Map<String, dynamic>? doctorDetails;

  /// Filled by `ProfileRepository` (not parsed here).
  final List<PostEntity>? posts;

  UserModel({
    super.id,
    required super.firstName,
    required super.lastName,
    required super.email,
    super.phone,
    required super.role,
    super.gender,
    super.birthDate,
    super.specialization,
    super.subSpecialization,
    super.vetLicenseUrl,
    super.frontNationalIdUrl,
    super.backNationalIdUrl,
    super.isVerified,
    super.isFollowing,
    super.photoUrl,
    super.coverUrl,
    super.joinedAt,
    super.postsCount,
    super.followersCount,
    super.followingCount,
    super.interests,
    this.petOwnerDetails,
    this.doctorDetails,
    this.posts,
    super.publicPetView,
    super.receiveChatFromOtherUsers,
  });

  /// Builds a model from an entity (keeps the entity's data).
  factory UserModel.fromEntity(UserEntity user) {
    if (user is UserModel) return user;
    return UserModel(
      id: user.id,
      firstName: user.firstName,
      lastName: user.lastName,
      email: user.email,
      phone: user.phone,
      role: user.role,
      gender: user.gender,
      birthDate: user.birthDate,
      specialization: user.specialization,
      subSpecialization: user.subSpecialization,
      vetLicenseUrl: user.vetLicenseUrl,
      frontNationalIdUrl: user.frontNationalIdUrl,
      backNationalIdUrl: user.backNationalIdUrl,
      isVerified: user.isVerified,
      isFollowing: user.isFollowing,
      photoUrl: user.photoUrl,
      coverUrl: user.coverUrl,
      joinedAt: user.joinedAt,
      postsCount: user.postsCount,
      followersCount: user.followersCount,
      followingCount: user.followingCount,
      interests: user.interests,
      publicPetView: user.publicPetView,
      receiveChatFromOtherUsers: user.receiveChatFromOtherUsers,
    );
  }

  // ==========================================================
  // JSON
  // ==========================================================

  /// API names of the interests. The flag is `is<Name>` or `Is<Name>`.
  static const Map<PostCategory, String> _interestNames = {
    PostCategory.health: 'HealthAndCare',
    PostCategory.food: 'NutritionAndFood',
    PostCategory.training: 'TrainingAndBehavior',
    PostCategory.grooming: 'GroomingAndAppearances',
    PostCategory.stories: 'StoriesAndExperiences',
    PostCategory.travel: 'TravelAndTransport',
    PostCategory.adoption: 'AdoptionAndRescue',
    PostCategory.activities: 'UpbringingAndParenting',
  };

  /// The first value that is not null, trying the [keys] in order (the API
  /// sends the same field with different names).
  static dynamic _pick(Map data, List<String> keys) {
    for (final key in keys) {
      final value = data[key];
      if (value != null) return value;
    }
    return null;
  }

  static DateTime? _dateOf(dynamic value) =>
      value == null ? null : DateTime.tryParse(value.toString());

  static List<PostCategory> _parseInterests(Map data) => [
    for (final entry in _interestNames.entries)
      if (data['is${entry.value}'] == true || data['Is${entry.value}'] == true)
        entry.key,
  ];

  static UserType _parseRole(Map data) {
    final role = _pick(data, ['roleName', 'role', 'Role'])
        ?.toString()
        .toLowerCase();
    if (role == 'doctor' || role == 'vet') return UserType.vet;
    if (role == 'admin') return UserType.admin;
    return UserType.petOwner;
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;
    final Map docDetails = data['doctorDetails'] ?? {};

    String firstName = _pick(data, ['firstName', 'FirstName']) ?? '';
    String lastName = _pick(data, ['lastName', 'LastName']) ?? '';
    if (firstName.isEmpty && lastName.isEmpty && data['fullName'] != null) {
      final parts = data['fullName'].toString().trim().split(' ');
      firstName = parts.isNotEmpty ? parts.first : '';
      lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    }

    final rawGender = _pick(data, ['gender', 'Gender']);

    return UserModel(
      id:
          _pick(data, ['id', 'userId', 'UserId'])?.toString() ?? '',
      firstName: firstName,
      lastName: lastName,
      photoUrl:
          _pick(data, [
            'photoUrl',
            'profilePhotoUrl',
            'ProfilePhotoUrl',
            'profilePicture',
            'ProfilePicture',
          ])?.toString() ??
          '',
      email: _pick(data, ['email', 'Email']) ?? '',
      phone: _pick(data, ['phoneNumber', 'PhoneNumber']),
      role: _parseRole(data),
      gender: rawGender is int ? rawGender : int.tryParse('$rawGender'),
      birthDate: _dateOf(_pick(data, ['dateOfBirth', 'DateOfBirth'])),
      joinedAt: _dateOf(_pick(data, ['joinedDate', 'joinedAt', 'JoinedAt'])),
      specialization:
          docDetails['specialization'] ??
          _pick(data, ['specialization', 'Specialization']),
      subSpecialization:
          docDetails['subSpecialization'] ??
          _pick(data, ['subSpecialization', 'SubSpecialization']),
      vetLicenseUrl:
          docDetails['unionMembershipCard'] ??
          _pick(data, ['vetLicenseUrl', 'UnionMembershipCard']),
      frontNationalIdUrl:
          docDetails['frontNationalId'] ??
          _pick(data, ['frontNationalIdUrl', 'FrontNationalID']),
      backNationalIdUrl:
          docDetails['backNationalId'] ??
          _pick(data, ['backNationalIdUrl', 'BackNationalID']),
      isVerified: _pick(data, ['isVerified', 'IsVerified']) ?? false,
      isFollowing: _pick(data, ['isFollowing', 'IsFollowing']) ?? false,
      coverUrl: _pick(data, ['coverPhotoUrl', 'coverPicture', 'CoverPicture']),
      postsCount:
          _pick(data, ['numberOfPosts', 'postsCount', 'PostsCount']) ?? 0,
      followersCount:
          _pick(data, ['numberOfFollowers', 'followersCount', 'FollowersCount']) ??
          0,
      followingCount:
          _pick(data, ['numberOfFollowing', 'followingCount', 'FollowingCount']) ??
          0,
      interests: _parseInterests(data),
      petOwnerDetails: data['petOwnerDetails'],
      doctorDetails: data['doctorDetails'],
      publicPetView: _pick(data, ['publicPetView', 'PublicPetView']) ?? true,
      receiveChatFromOtherUsers:
          _pick(data, [
            'reciveChatFromOtherUsers',
            'recivechatfromotherusers',
            'Recivechatfromotherusers',
          ]) ??
          true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'FirstName': firstName,
      'LastName': lastName,
      'Email': email,
      'PhoneNumber': phone,
      'Role': role == UserType.admin
          ? 'Admin'
          : (role == UserType.vet ? 'Doctor' : 'PetOwner'),
      'Gender': gender,
      'DateOfBirth': birthDate?.toIso8601String(),
      'JoinedAt': joinedAt?.toIso8601String(),
      'ProfilePicture': photoUrl,
      'CoverPicture': coverUrl,

      'Specialization': specialization,
      'SupSpecialization': subSpecialization,
      'UnionMembershipCard': vetLicenseUrl,
      'FrontNationalID': frontNationalIdUrl,
      'BackNationalID': backNationalIdUrl,
      'IsVerified': isVerified,

      for (final entry in _interestNames.entries)
        'Is${entry.value}': interests.contains(entry.key),

      'petOwnerDetails': petOwnerDetails,
      'doctorDetails': doctorDetails,
      'publicPetView': publicPetView,
      'recivechatfromotherusers': receiveChatFromOtherUsers,
    };
  }

  // ==========================================================
  // copyWith
  // ==========================================================
  UserModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    int? gender,
    DateTime? birthDate,
    UserType? role,
    String? specialization,
    String? subSpecialization,
    String? vetLicenseUrl,
    String? frontNationalIdUrl,
    String? backNationalIdUrl,
    bool? isVerified,
    bool? isFollowing,
    String? photoUrl,
    String? coverUrl,
    DateTime? joinedAt,
    int? postsCount,
    int? followersCount,
    int? followingCount,
    List<PostCategory>? interests,
    Map<String, dynamic>? petOwnerDetails,
    Map<String, dynamic>? doctorDetails,
    List<PostEntity>? posts,
    bool? publicPetView,
    bool? receiveChatFromOtherUsers,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      role: role ?? this.role,
      specialization: specialization ?? this.specialization,
      subSpecialization: subSpecialization ?? this.subSpecialization,
      vetLicenseUrl: vetLicenseUrl ?? this.vetLicenseUrl,
      frontNationalIdUrl: frontNationalIdUrl ?? this.frontNationalIdUrl,
      backNationalIdUrl: backNationalIdUrl ?? this.backNationalIdUrl,
      isVerified: isVerified ?? this.isVerified,
      isFollowing: isFollowing ?? this.isFollowing,
      photoUrl: photoUrl ?? this.photoUrl,
      coverUrl: coverUrl ?? this.coverUrl,
      joinedAt: joinedAt ?? this.joinedAt,
      interests: interests ?? this.interests,
      postsCount: postsCount ?? this.postsCount,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      petOwnerDetails: petOwnerDetails ?? this.petOwnerDetails,
      doctorDetails: doctorDetails ?? this.doctorDetails,
      posts: posts ?? this.posts,
      publicPetView: publicPetView ?? this.publicPetView,
      receiveChatFromOtherUsers:
          receiveChatFromOtherUsers ?? this.receiveChatFromOtherUsers,
    );
  }
}
