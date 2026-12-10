import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/settings/domain/repositories/account_repository.dart';
import 'package:rafiq/features/settings/presentation/cubit/account_action_state.dart';
import 'package:rafiq/features/settings/presentation/cubit/password_failure_key.dart';

class DeleteAccountCubit extends Cubit<AccountActionState> {
  DeleteAccountCubit(this._repository, {required this.endSession})
    : super(const ActionIdle());

  final AccountRepository _repository;

  /// Clears the local session after the account is deleted.
  final Future<void> Function() endSession;

  Future<void> delete(String password) async {
    if (state is ActionInProgress) return;
    emit(const ActionInProgress());
    try {
      await _repository.deleteAccount(password);
      await endSession();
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
