part of 'register_cubit.dart';

sealed class RegisterState extends Equatable {
  const RegisterState();

  @override
  List<Object> get props => [];
}

final class RegisterInitial extends RegisterState {}

final class RegisterLoading extends RegisterState {}

final class RegisterSuccess extends RegisterState {
  final String message;

  const RegisterSuccess({required this.message});

  @override
  List<Object> get props => [message];
}

final class RegisterFailure extends RegisterState {
  final String errorMessage;

  const RegisterFailure({required this.errorMessage});

  @override
  List<Object> get props => [errorMessage];
}

// Checking the email.
class EmailCheckLoading extends RegisterState {}

// The email is free.
class EmailAvailable extends RegisterState {}

// The email is already registered.
class EmailTaken extends RegisterState {
  final String message;
  const EmailTaken({required this.message});

  @override
  List<Object> get props => [message];
}

// The email check could not run (no connection, server error).
class EmailCheckFailure extends RegisterState {
  final String errorKey;
  const EmailCheckFailure({required this.errorKey});

  @override
  List<Object> get props => [errorKey];
}