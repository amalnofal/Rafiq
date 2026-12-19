import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/app/app_providers.dart';
import 'package:rafiq/app/network_error_notifier.dart';
import 'package:rafiq/app/rafiq_app.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/cache_helper.dart';
import 'package:rafiq/core/storage/token_storage.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:timeago/timeago.dart' as timeago;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Portrait only (phones and tablets).
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  await CacheHelper.init();
  await setupServiceLocator(onNetworkError: showNetworkError);

  timeago.setLocaleMessages('ar', timeago.ArMessages());
  timeago.setLocaleMessages('en', timeago.EnMessages());

  // Show the saved profile at once.
  final profileCubit = getIt<ProfileCubit>()..loadFromCache();

  final onBoardingSeen = CacheHelper.getData(key: 'onBoardingSeen') ?? false;
  final token = getIt<TokenStorage>().accessToken;
  final isLoggedIn = token != null && token.isNotEmpty;

  final startRoute = !onBoardingSeen
      ? '/onboarding'
      : (isLoggedIn ? '/home' : '/login');

  // Reload the profile in the background, only when someone is logged in.
  if (isLoggedIn) unawaited(profileCubit.refresh());

  runApp(
    MultiBlocProvider(
      providers: appProviders(),
      child: RafiqApp(initialRoute: startRoute),
    ),
  );
}
