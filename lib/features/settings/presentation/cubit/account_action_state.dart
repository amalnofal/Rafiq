import 'package:equatable/equatable.dart';

/// State of a one-shot action such as "change password" or "delete account".
sealed class AccountActionState extends Equatable {
  const AccountActionState();

  @override
  List<Object?> get props => [];
}

class ActionIdle extends AccountActionState {
  const ActionIdle();
}

class ActionInProgress extends AccountActionState {
  const ActionInProgress();
}

class ActionSuccess extends AccountActionState {
  const ActionSuccess();
}

class ActionFailed extends AccountActionState {
  const ActionFailed(this.errorKey);

  /// `connectionError`, `wrongPassword` or `unexpectedError`.
  final String errorKey;

  @override
  List<Object?> get props => [errorKey];
}
