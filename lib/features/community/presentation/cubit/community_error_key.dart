import 'package:rafiq/core/error/failure.dart';

/// Maps a failure to the key used by the localized error messages.
String communityErrorKey(Object e) => switch (e) {
  NetworkFailure() => 'connectionError',
  UnauthorizedFailure() => 'sessionExpired',
  ServerFailure() => 'serverError',
  _ => 'unexpectedError',
};
