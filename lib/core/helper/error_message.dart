import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';

/// The localized text of an error key, or null when the key is unknown
/// (for example a message sent by the server).
String? knownErrorMessage(BuildContext context, String? key) {
  final l10n = context.l10n;
  return switch (key) {
    'connectionError' => l10n.connectionError,
    'sessionExpired' => l10n.sessionExpired,
    'serverError' => l10n.serverError,
    'unexpectedError' => l10n.unexpectedError,
    'imageUpdateFailed' => l10n.imageUpdateFailed,
    'quantityNotAvailable' => l10n.requestedQuantityNotAvailable,
    'wrongPassword' => l10n.wrongPassword,
    'wrongCredentials' => l10n.wrongCredentials,
    'userNotFound' => l10n.userNotFound,
    'invalidCode' => l10n.invalidCode,
    'registrationFailed' => l10n.registrationFailed,
    'emailAlreadyExists' => l10n.emailAlreadyExists,
    _ => null,
  };
}

/// The one place that turns an error key from a Cubit state into a message.
/// An unknown or missing key shows the generic error.
String errorMessage(BuildContext context, String? key) =>
    knownErrorMessage(context, key) ?? context.l10n.unexpectedError;
