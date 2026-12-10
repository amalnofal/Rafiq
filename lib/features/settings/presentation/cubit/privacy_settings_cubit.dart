import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/settings/domain/entities/privacy_settings.dart';
import 'package:rafiq/features/settings/domain/repositories/privacy_repository.dart';
import 'package:rafiq/features/settings/presentation/cubit/settings_cubit.dart';

part 'privacy_settings_state.dart';

class PrivacySettingsCubit extends Cubit<PrivacySettingsState> {
  PrivacySettingsCubit({
    required PrivacyRepository repository,
    required SettingsCubit settingsCubit,
    required String userId,
  }) : _repository = repository,
       _settingsCubit = settingsCubit,
       _userId = userId,
       super(const PrivacySettingsLoading());

  final PrivacyRepository _repository;
  final SettingsCubit _settingsCubit;
  final String _userId;

  Future<void> load() async {
    emit(const PrivacySettingsLoading());
    try {
      emit(PrivacySettingsLoaded(await _repository.getSettings()));
    } on Failure catch (f) {
      emit(PrivacySettingsError(_errorKey(f)));
    } catch (_) {
      emit(const PrivacySettingsError('unexpectedError'));
    }
  }

  Future<void> setPublicPetView(bool value) =>
      _save((s) => s.copyWith(publicPetView: value));

  Future<void> setReceiveChat(bool value) =>
      _save((s) => s.copyWith(receiveChatFromOtherUsers: value));

  /// Applies the change at once, then saves. Restores the old value on failure.
  Future<void> _save(PrivacySettings Function(PrivacySettings) change) async {
    final current = state;
    if (current is! PrivacySettingsLoaded) return;

    final updated = change(current.settings);
    emit(PrivacySettingsLoaded(updated));

    try {
      await _repository.updateSettings(
        userId: _userId,
        languageCode: _settingsCubit.state.languageCode,
        settings: updated,
      );
    } on Failure catch (f) {
      emit(PrivacySettingsLoaded(current.settings, saveErrorKey: _errorKey(f)));
    } catch (_) {
      emit(
        PrivacySettingsLoaded(
          current.settings,
          saveErrorKey: 'unexpectedError',
        ),
      );
    }
  }

  String _errorKey(Failure f) => switch (f) {
    NetworkFailure() => 'connectionError',
    _ => 'unexpectedError',
  };

  // Ignore emits after the cubit is closed.
  @override
  void emit(PrivacySettingsState state) {
    if (!isClosed) super.emit(state);
  }
}
