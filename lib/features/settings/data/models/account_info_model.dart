import 'package:rafiq/features/settings/domain/entities/account_info.dart';

class AccountInfoModel extends AccountInfo {
  const AccountInfoModel({
    required super.firstName,
    required super.lastName,
    required super.email,
    super.phone,
  });

  factory AccountInfoModel.fromJson(Map<String, dynamic> json) {
    return AccountInfoModel(
      firstName: json['firstName'] ?? json['FirstName'] ?? '',
      lastName: json['lastName'] ?? json['LastName'] ?? '',
      // `newEmail` is the key the server uses for the current email here.
      email: json['newEmail'] ?? json['email'] ?? json['Email'] ?? '',
      phone:
          json['newPhoneNumber'] ??
          json['phoneNumber'] ??
          json['PhoneNumber'] ??
          '',
    );
  }
}
