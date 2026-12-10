part of 'privacy_settings_cubit.dart';

sealed class PrivacySettingsState extends Equatable {
  const PrivacySettingsState();

  @override
  List<Object?> get props => [];
}

class PrivacySettingsLoading extends PrivacySettingsState {
  const PrivacySettingsLoading();
}

class PrivacySettingsError extends PrivacySettingsState {
  const PrivacySettingsError(this.errorKey);

  /// An l10n key: `connectionError` or `unexpectedError`.
  final String errorKey;

  @override
  List<Object?> get props => [errorKey];
}

class PrivacySettingsLoaded extends PrivacySettingsState {
  const PrivacySettingsLoaded(this.settings, {this.saveErrorKey});

  final PrivacySettings settings;

  /// Set when the last save failed and the old value was restored.
  final String? saveErrorKey;

  @override
  List<Object?> get props => [settings, saveErrorKey];
}
