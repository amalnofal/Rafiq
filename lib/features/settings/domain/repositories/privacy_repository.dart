import 'package:rafiq/features/settings/domain/entities/privacy_settings.dart';

abstract class PrivacyRepository {
  /// Loads the privacy settings from the server. Throws a [Failure] on error.
  Future<PrivacySettings> getSettings();

  /// Sends all settings back to the server. Throws a [Failure] on error.
  Future<void> updateSettings({
    required String userId,
    required String languageCode,
    required PrivacySettings settings,
  });
}
