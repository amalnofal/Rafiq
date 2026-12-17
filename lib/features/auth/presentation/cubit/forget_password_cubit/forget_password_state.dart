part of 'forget_password_cubit.dart';

abstract class ForgetPasswordState {}

class ForgetPasswordInitial extends ForgetPasswordState {}

class ForgetPasswordLoading extends ForgetPasswordState {}

// Code sent: go to the OTP screen.
class SendCodeSuccess extends ForgetPasswordState {}

// Code verified: go to the new password screen.
class VerifyOtpSuccess extends ForgetPasswordState {}

// Password changed: go to the login screen.
class ResetPasswordSuccess extends ForgetPasswordState {}

class ForgetPasswordFailure extends ForgetPasswordState {
  final String errMessage;
  ForgetPasswordFailure({required this.errMessage});
}