import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/settings/domain/entities/account_info.dart';
import 'package:rafiq/features/settings/domain/repositories/account_repository.dart';

part 'account_info_state.dart';

/// Loads and edits the basic account info (name, email, phone).
/// Keeps [ProfileCubit] in sync so the rest of the app shows the new values.
class AccountInfoCubit extends Cubit<AccountInfoState> {
  AccountInfoCubit({
    required AccountRepository repository,
    required ProfileCubit profileCubit,
  }) : _repository = repository,
       _profileCubit = profileCubit,
       super(const AccountInfoLoading());

  final AccountRepository _repository;
  final ProfileCubit _profileCubit;

  Future<void> load() async {
    emit(const AccountInfoLoading());
    try {
      final info = _withKnownEmail(await _repository.getAccountInfo());
      await _syncProfile(info);
      emit(AccountInfoLoaded(info));
    } on Failure catch (f) {
      emit(AccountInfoError(_errorKey(f)));
    } catch (_) {
      emit(const AccountInfoError('unexpectedError'));
    }
  }

  /// Sends only the parts that changed, then reloads the saved values.
  Future<void> save(AccountInfo edited) async {
    final current = state;
    if (current is! AccountInfoLoaded || current.isSaving) return;
    final old = current.info;

    emit(AccountInfoLoaded(old, isSaving: true));
    try {
      if (edited.firstName != old.firstName ||
          edited.lastName != old.lastName) {
        await _repository.updateName(
          firstName: edited.firstName,
          lastName: edited.lastName,
        );
      }
      if (edited.email.isNotEmpty && edited.email != old.email) {
        await _repository.updateEmail(edited.email);
      }
      if (edited.phone != old.phone) {
        await _repository.updatePhone(edited.phone);
      }

      final saved = await _reload(fallback: edited);
      await _syncProfile(saved);
      emit(AccountInfoLoaded(saved, saved: true));
    } on Failure catch (f) {
      emit(AccountInfoLoaded(old, saveErrorKey: _errorKey(f)));
    } catch (_) {
      emit(AccountInfoLoaded(old, saveErrorKey: 'unexpectedError'));
    }
  }

  /// The save already worked, so a failed reload falls back to what we sent.
  Future<AccountInfo> _reload({required AccountInfo fallback}) async {
    try {
      return _withKnownEmail(await _repository.getAccountInfo());
    } catch (_) {
      return fallback;
    }
  }

  /// The server may leave the email empty. Keep the one we already know.
  AccountInfo _withKnownEmail(AccountInfo info) {
    final known = _profileCubit.user?.email ?? '';
    if (info.email.isNotEmpty || known.isEmpty) return info;
    return AccountInfo(
      firstName: info.firstName,
      lastName: info.lastName,
      email: known,
      phone: info.phone,
    );
  }

  Future<void> _syncProfile(AccountInfo info) => _profileCubit.applyBasicInfo(
    firstName: info.firstName,
    lastName: info.lastName,
    email: info.email,
    phone: info.phone,
  );

  String _errorKey(Failure f) => switch (f) {
    NetworkFailure() => 'connectionError',
    _ => 'unexpectedError',
  };

  // Ignore emits after the cubit is closed.
  @override
  void emit(AccountInfoState state) {
    if (!isClosed) super.emit(state);
  }
}
