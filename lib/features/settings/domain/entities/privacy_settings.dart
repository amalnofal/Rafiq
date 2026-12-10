import 'package:equatable/equatable.dart';

/// The privacy options the user can change on the server.
class PrivacySettings extends Equatable {
  const PrivacySettings({
    this.publicPetView = true,
    this.publicProfileView = true,
    this.showPhoneNumber = true,
    this.receiveChatFromOtherUsers = true,
  });

  final bool publicPetView;
  final bool publicProfileView;
  final bool showPhoneNumber;
  final bool receiveChatFromOtherUsers;

  PrivacySettings copyWith({
    bool? publicPetView,
    bool? publicProfileView,
    bool? showPhoneNumber,
    bool? receiveChatFromOtherUsers,
  }) {
    return PrivacySettings(
      publicPetView: publicPetView ?? this.publicPetView,
      publicProfileView: publicProfileView ?? this.publicProfileView,
      showPhoneNumber: showPhoneNumber ?? this.showPhoneNumber,
      receiveChatFromOtherUsers:
          receiveChatFromOtherUsers ?? this.receiveChatFromOtherUsers,
    );
  }

  @override
  List<Object> get props => [
    publicPetView,
    publicProfileView,
    showPhoneNumber,
    receiveChatFromOtherUsers,
  ];
}
