import 'package:rafiq/app/app_keys.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';

DateTime? _lastErrorTime;

/// Shows "no connection" from anywhere (the Dio client calls it).
/// At most once every 3 seconds, so a burst of failed calls shows one message.
void showNetworkError() {
  final context = navigatorKey.currentContext;
  if (context == null) return;

  final now = DateTime.now();
  if (_lastErrorTime != null &&
      now.difference(_lastErrorTime!).inSeconds <= 3) {
    return;
  }
  _lastErrorTime = now;

  showSnackBar(context, context.l10n.connectionError, isError: true);
}
