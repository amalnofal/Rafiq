import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/core/error/error_key.dart';

/// Maps a failure of a password-protected call to an l10n error key.
/// The server answers 400/401 when the password is wrong.
String passwordFailureKey(Failure f) => switch (f) {
  BadRequestFailure() || UnauthorizedFailure() => 'wrongPassword',
  _ => errorKeyOf(f),
};
