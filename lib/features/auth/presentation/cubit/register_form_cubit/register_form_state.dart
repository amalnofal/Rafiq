part of 'register_form_cubit.dart';

/// The parts of the register form that are not plain text fields.
class RegisterFormState extends Equatable {
  const RegisterFormState({
    this.currentPage = 0,
    this.gender,
    this.accountType,
    this.frontId,
    this.backId,
    this.unionCard,
  });

  final int currentPage;

  /// 0 or 1, as sent to the server.
  final int? gender;
  final AccountType? accountType;

  // Doctor documents.
  final File? frontId;
  final File? backId;
  final File? unionCard;

  bool get hasAllDoctorDocuments =>
      frontId != null && backId != null && unionCard != null;

  @override
  List<Object?> get props => [
    currentPage,
    gender,
    accountType,
    frontId,
    backId,
    unionCard,
  ];
}
