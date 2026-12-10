import 'package:dio/dio.dart';
import 'package:rafiq/features/settings/data/models/privacy_settings_model.dart';

class PrivacyRemoteDataSource {
  PrivacyRemoteDataSource(this._dio);

  final Dio _dio;

  static const _settingsPath = '/User/settings';
  static const _updatePath = '/User/update-settings';

  Future<PrivacySettingsModel> getSettings() async {
    final response = await _dio.get(_settingsPath);
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    return PrivacySettingsModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> updateSettings(Map<String, dynamic> body) async {
    await _dio.patch(_updatePath, data: body);
  }
}
