import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/settings/domain/repositories/account_repository.dart';
import 'package:rafiq/features/settings/presentation/cubit/account_action_state.dart';
import 'package:rafiq/features/settings/presentation/cubit/password_failure_key.dart';

class ChangePasswordCubit extends Cubit<AccountActionState> {
  ChangePasswordCubit(this._repository) : super(const ActionIdle());

  final AccountRepository _repository;

  Future<void> submit({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    if (state is ActionInProgress) return;
    emit(const ActionInProgress());
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      emit(const ActionSuccess());
    } on Failure catch (f) {
      emit(ActionFailed(passwordFailureKey(f)));
    } catch (_) {
      emit(const ActionFailed('unexpectedError'));
    }
  }

  // Ignore emits after the cubit is closed.
  @override
  void emit(AccountActionState state) {
    if (!isClosed) super.emit(state);
  }
}
