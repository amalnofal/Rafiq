import 'package:dio/dio.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/settings/data/datasources/privacy_remote_data_source.dart';
import 'package:rafiq/features/settings/data/models/privacy_settings_model.dart';
import 'package:rafiq/features/settings/domain/entities/privacy_settings.dart';
import 'package:rafiq/features/settings/domain/repositories/privacy_repository.dart';

class PrivacyRepositoryImpl implements PrivacyRepository {
  PrivacyRepositoryImpl(this._remote);

  final PrivacyRemoteDataSource _remote;

  @override
  Future<PrivacySettings> getSettings() async {
    try {
      return await _remote.getSettings();
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }

  @override
  Future<void> updateSettings({
    required String userId,
    required String languageCode,
    required PrivacySettings settings,
  }) async {
    try {
      await _remote.updateSettings(
        PrivacySettingsModel.toRequestJson(
          userId: userId,
          languageCode: languageCode,
          settings: settings,
        ),
      );
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}
