import 'package:rafiq/core/error/failure.dart';

/// Maps any error to the key of a localized message (see `errorMessage`).
/// Cubits use it for the common cases and add their own keys only when a
/// feature needs a specific message (wrong password, invalid code, ...).
String errorKeyOf(Object e) => switch (e) {
  NetworkFailure() => 'connectionError',
  UnauthorizedFailure() => 'sessionExpired',
  ServerFailure() => 'serverError',
  _ => 'unexpectedError',
};
