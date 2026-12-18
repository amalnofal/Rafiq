import 'package:material_ui/material_ui.dart';

/// Keys of the root navigator and messenger, for code that has no context.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> snackbarKey =
    GlobalKey<ScaffoldMessengerState>();
