import 'package:rafiq/features/settings/domain/entities/privacy_settings.dart';

class PrivacySettingsModel extends PrivacySettings {
  const PrivacySettingsModel({
    super.publicPetView,
    super.publicProfileView,
    super.showPhoneNumber,
    super.receiveChatFromOtherUsers,
  });

  factory PrivacySettingsModel.fromJson(Map<String, dynamic> json) {
    return PrivacySettingsModel(
      publicPetView: json['publicPetView'] ?? true,
      publicProfileView: json['publicProfileView'] ?? true,
      showPhoneNumber: json['showPhoneNumber'] ?? true,
      // The server spells this key in different ways.
      receiveChatFromOtherUsers:
          json['reciveChatFromOtherUsers'] ??
          json['recivechatfromotherusers'] ??
          true,
    );
  }

  /// Body for PATCH User/update-settings.
  static Map<String, dynamic> toRequestJson({
    required String userId,
    required String languageCode,
    required PrivacySettings settings,
  }) {
    return {
      'userId': int.tryParse(userId) ?? 0,
      'preferredLanguage': languageCode,
      'publicPetView': settings.publicPetView,
      'publicProfileView': settings.publicProfileView,
      'showPhoneNumber': settings.showPhoneNumber,
      'recivechatfromotherusers': settings.receiveChatFromOtherUsers,
    };
  }
}
