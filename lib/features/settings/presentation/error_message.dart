import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';

/// Turns an error key from a settings cubit into a localized message.
String settingsErrorMessage(BuildContext context, String? key) => switch (key) {
  'connectionError' => context.l10n.connectionError,
  'wrongPassword' => context.l10n.wrongPassword,
  _ => context.l10n.unexpectedError,
};
