import 'package:equatable/equatable.dart';

/// The basic account data the user can edit.
class AccountInfo extends Equatable {
  const AccountInfo({
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone = '',
  });

  final String firstName;
  final String lastName;
  final String email;

  /// Empty when the user has no phone number.
  final String phone;

  @override
  List<Object> get props => [firstName, lastName, email, phone];
}
