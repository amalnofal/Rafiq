import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/widgets/no_internet_widget.dart';

/// The one error screen for pages that load from the API.
/// Pass the error key of a Cubit state: `connectionError` shows the
/// "no internet" look, anything else shows a generic error.
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    required this.errorKey,
    required this.onRetry,
  });

  final String? errorKey;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (errorKey == 'connectionError') {
      return NoInternetWidget(onRetry: onRetry);
    }
    return NoInternetWidget(
      icon: Icons.error_outline_rounded,
      title: context.l10n.unexpectedError,
      message: '',
      onRetry: onRetry,
    );
  }
}
