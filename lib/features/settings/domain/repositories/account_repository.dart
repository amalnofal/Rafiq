import 'package:rafiq/features/settings/domain/entities/account_info.dart';

/// Account operations. Every method throws a [Failure] on error.
abstract class AccountRepository {
  Future<AccountInfo> getAccountInfo();

  Future<void> updateName({
    required String firstName,
    required String lastName,
  });

  Future<void> updateEmail(String newEmail);

  /// An empty [phone] removes the phone number.
  Future<void> updatePhone(String phone);

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  });

  Future<void> deleteAccount(String password);
}
