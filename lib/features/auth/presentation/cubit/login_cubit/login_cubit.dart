import 'dart:developer';
import 'package:rafiq/core/error/error_key.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/auth/domain/repositories/auth_repository.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository _authRepository;

  LoginCubit(this._authRepository) : super(LoginInitial());

  void userLogin({required String email, required String password}) async {
    emit(LoginLoading());

    try {
      await _authRepository.login(email: email, password: password);
      emit(LoginSuccess());
    } on Failure catch (f) {
      emit(LoginFailure(errMessage: _loginErrorKey(f)));
    } catch (e) {
      log("Login failed: $e");
      emit(LoginFailure(errMessage: "unexpectedError"));
    }
  }

  String _loginErrorKey(Failure f) => switch (f) {
    BadRequestFailure() || UnauthorizedFailure() => 'wrongCredentials',
    NotFoundFailure() => 'userNotFound',
    _ => errorKeyOf(f),
  };
}
