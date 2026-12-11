import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';

/// Turns an error key from `ProfileImagesCubit` into a localized message.
String imageUploadErrorMessage(BuildContext context, String key) =>
    switch (key) {
      'imageUpdateFailed' => context.l10n.imageUpdateFailed,
      'sessionExpired' => context.l10n.sessionExpired,
      'serverError' => context.l10n.serverError,
      'connectionError' => context.l10n.connectionError,
      _ => context.l10n.unexpectedError,
    };
