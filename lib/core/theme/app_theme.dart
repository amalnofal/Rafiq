import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/theme/dark_theme.dart';
import 'package:rafiq/core/theme/light_theme.dart';

class AppTheme {
  static ThemeData light() => LightTheme.getTheme();

  static ThemeData dark() => DarkTheme.getTheme();
}
