part of 'settings_cubit.dart';

class SettingsState extends Equatable {
  const SettingsState({required this.languageCode, required this.isDarkMode});

  final String languageCode;
  final bool isDarkMode;

  Locale get locale => Locale(languageCode);

  SettingsState copyWith({String? languageCode, bool? isDarkMode}) {
    return SettingsState(
      languageCode: languageCode ?? this.languageCode,
      isDarkMode: isDarkMode ?? this.isDarkMode,
    );
  }

  @override
  List<Object> get props => [languageCode, isDarkMode];
}
