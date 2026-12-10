import 'package:dio/dio.dart';
import 'package:rafiq/features/settings/data/models/account_info_model.dart';

class AccountRemoteDataSource {
  AccountRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AccountInfoModel> getAccountInfo() async {
    final response = await _dio.get('/User/profile-phone-email-name');
    final body = response.data;
    final data = (body is Map && body['data'] != null) ? body['data'] : body;
    return AccountInfoModel.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> updateName(String firstName, String lastName) async {
    await _dio.put(
      '/User/update-name',
      data: {'firstName': firstName, 'lastName': lastName},
    );
  }

  Future<void> updateEmail(String newEmail) async {
    await _dio.put('/User/update-email', data: {'newEmail': newEmail});
  }

  Future<void> updatePhone(String newPhoneNumber) async {
    await _dio.put(
      '/User/change-phone-number',
      data: {'newPhoneNumber': newPhoneNumber},
    );
  }

  Future<void> deletePhone() async {
    await _dio.delete('/User/delete-phone-number');
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await _dio.put(
      '/User/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
    );
  }

  Future<void> deleteAccount(String password) async {
    await _dio.delete('/User/delete-account', data: {'password': password});
  }
}
