part of 'account_info_cubit.dart';

sealed class AccountInfoState extends Equatable {
  const AccountInfoState();

  @override
  List<Object?> get props => [];
}

class AccountInfoLoading extends AccountInfoState {
  const AccountInfoLoading();
}

class AccountInfoError extends AccountInfoState {
  const AccountInfoError(this.errorKey);

  /// `connectionError` or `unexpectedError`.
  final String errorKey;

  @override
  List<Object?> get props => [errorKey];
}

class AccountInfoLoaded extends AccountInfoState {
  const AccountInfoLoaded(
    this.info, {
    this.isSaving = false,
    this.saved = false,
    this.saveErrorKey,
  });

  final AccountInfo info;
  final bool isSaving;

  /// True once, right after a successful save.
  final bool saved;

  /// Set once, right after a failed save.
  final String? saveErrorKey;

  @override
  List<Object?> get props => [info, isSaving, saved, saveErrorKey];
}
