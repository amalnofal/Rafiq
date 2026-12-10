import 'package:dio/dio.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/settings/data/datasources/account_remote_data_source.dart';
import 'package:rafiq/features/settings/domain/entities/account_info.dart';
import 'package:rafiq/features/settings/domain/repositories/account_repository.dart';

class AccountRepositoryImpl implements AccountRepository {
  AccountRepositoryImpl(this._remote);

  final AccountRemoteDataSource _remote;

  @override
  Future<AccountInfo> getAccountInfo() => _guard(_remote.getAccountInfo);

  @override
  Future<void> updateName({
    required String firstName,
    required String lastName,
  }) => _guard(() => _remote.updateName(firstName, lastName));

  @override
  Future<void> updateEmail(String newEmail) =>
      _guard(() => _remote.updateEmail(newEmail));

  @override
  Future<void> updatePhone(String phone) => _guard(
    () => phone.isEmpty ? _remote.deletePhone() : _remote.updatePhone(phone),
  );

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) => _guard(
    () => _remote.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    ),
  );

  @override
  Future<void> deleteAccount(String password) =>
      _guard(() => _remote.deleteAccount(password));

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}
