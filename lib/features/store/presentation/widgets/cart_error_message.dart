import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/features/profile/presentation/widgets/image_upload_message.dart';

/// Turns an error key from `CartCubit` into a localized message.
String cartErrorMessage(BuildContext context, String key) =>
    key == 'quantityNotAvailable'
    ? context.l10n.requestedQuantityNotAvailable
    : imageUploadErrorMessage(context, key);
