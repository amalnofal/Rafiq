import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/settings/data/datasources/settings_local_data_source.dart';

part 'settings_state.dart';

/// Holds the app language and theme. Replaces the old AppController.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._local) : super(_initialState(_local));

  final SettingsLocalDataSource _local;

  static const supportedLanguages = ['ar', 'en'];

  static SettingsState _initialState(SettingsLocalDataSource local) {
    final saved = local.readLanguage();
    final system = PlatformDispatcher.instance.locale.languageCode;
    final candidate = saved ?? system;

    return SettingsState(
      languageCode: supportedLanguages.contains(candidate) ? candidate : 'en',
      isDarkMode: local.readDarkMode() ?? false,
    );
  }

  Future<void> setLanguage(String languageCode) async {
    if (!supportedLanguages.contains(languageCode)) return;
    if (languageCode == state.languageCode) return;

    emit(state.copyWith(languageCode: languageCode));
    await _local.saveLanguage(languageCode);
  }

  Future<void> toggleTheme() async {
    final isDarkMode = !state.isDarkMode;

    emit(state.copyWith(isDarkMode: isDarkMode));
    await _local.saveDarkMode(isDarkMode);
  }
}
