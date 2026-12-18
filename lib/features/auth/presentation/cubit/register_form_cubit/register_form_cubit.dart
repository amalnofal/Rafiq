import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/auth/domain/entities/account_type.dart';

part 'register_form_state.dart';

/// Holds the register form values that are shared by the register pages
/// (step, gender, account type and the doctor documents).
/// The text fields live in `RegisterFormFields`.
class RegisterFormCubit extends Cubit<RegisterFormState> {
  RegisterFormCubit() : super(const RegisterFormState());

  void setPage(int page) => emit(_copy(currentPage: page));

  void setGender(int gender) => emit(_copy(gender: gender));

  void setAccountType(AccountType type) => emit(_copy(accountType: type));

  /// Pass null to remove the picture.
  void setFrontId(File? file) => emit(
    RegisterFormState(
      currentPage: state.currentPage,
      gender: state.gender,
      accountType: state.accountType,
      frontId: file,
      backId: state.backId,
      unionCard: state.unionCard,
    ),
  );

  void setBackId(File? file) => emit(
    RegisterFormState(
      currentPage: state.currentPage,
      gender: state.gender,
      accountType: state.accountType,
      frontId: state.frontId,
      backId: file,
      unionCard: state.unionCard,
    ),
  );

  void setUnionCard(File? file) => emit(
    RegisterFormState(
      currentPage: state.currentPage,
      gender: state.gender,
      accountType: state.accountType,
      frontId: state.frontId,
      backId: state.backId,
      unionCard: file,
    ),
  );

  RegisterFormState _copy({
    int? currentPage,
    int? gender,
    AccountType? accountType,
  }) => RegisterFormState(
    currentPage: currentPage ?? state.currentPage,
    gender: gender ?? state.gender,
    accountType: accountType ?? state.accountType,
    frontId: state.frontId,
    backId: state.backId,
    unionCard: state.unionCard,
  );
}
