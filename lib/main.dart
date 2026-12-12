import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:rafiq/core/controller/appointment_provider.dart';
import 'package:rafiq/core/controller/clinic_provider.dart';
import 'package:rafiq/core/controller/collar_provider.dart';
import 'package:rafiq/core/controller/community_provider.dart';
import 'package:rafiq/core/controller/pet_provider.dart';
import 'package:rafiq/core/controller/store_provider.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/cache_helper.dart';
import 'package:rafiq/core/helper/custom_snackbar.dart';
import 'package:rafiq/core/helper/l10n_extension.dart';
import 'package:rafiq/core/storage/token_storage.dart';
import 'package:rafiq/core/theme/app_theme.dart';
import 'package:rafiq/features/auth/presentation/cubit/forget_password_cubit/forget_password_cubit.dart';
import 'package:rafiq/features/auth/presentation/cubit/login_cubit/login_cubit.dart';
import 'package:rafiq/features/auth/presentation/cubit/register_cubit/register_cubit.dart';
import 'package:rafiq/features/auth/presentation/cubit/session_cubit/session_cubit.dart';
import 'package:rafiq/features/auth/presentation/pages/forget_pass.dart';
import 'package:rafiq/features/auth/presentation/pages/register_screen.dart';
import 'package:rafiq/features/auth/presentation/pages/login_screen.dart';
import 'package:rafiq/features/auth/presentation/widgets/session_expired_dialog.dart';
import 'package:rafiq/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:rafiq/features/chat/presentation/screens/conversations_screen.dart';
import 'package:rafiq/features/clinics/presentation/pages/clinics_screen.dart';
import 'package:rafiq/features/collar/presentation/pages/smart_collar_screen.dart';
import 'package:rafiq/features/community/presentation/pages/community_screen.dart';
import 'package:rafiq/features/home/presentation/pages/notifications_screen.dart';
import 'package:rafiq/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:rafiq/features/profile/presentation/pages/add_clinic_screen.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_images_cubit.dart';
import 'package:rafiq/features/profile/presentation/pages/add_pet_screen.dart';
import 'package:rafiq/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:rafiq/features/store/presentation/pages/store_screen.dart';
import 'package:rafiq/l10n/app_localizations.dart';
import 'package:rafiq/layout/main_layout.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:rafiq/features/pets/presentation/cubit/pet_actions_cubit.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> snackbarKey =
    GlobalKey<ScaffoldMessengerState>();
DateTime? _lastErrorTime;

void _showNetworkError() {
  final context = navigatorKey.currentContext;
  if (context == null) return;

  final now = DateTime.now();
  if (_lastErrorTime != null &&
      now.difference(_lastErrorTime!).inSeconds <= 3) {
    return;
  }
  _lastErrorTime = now;

  try {
    showSnackBar(context, context.l10n.connectionError, isError: true);
  } catch (_) {}
}

/// Pets and clinics still come inside the profile response.
void _syncPetsAndClinics(
  UserModel user, {
  required PetProvider pets,
  required ClinicProvider clinics,
}) {
  final raw = <String, dynamic>{
    'petOwnerDetails': user.petOwnerDetails,
    'doctorDetails': user.doctorDetails,
  };
  pets.setPetsFromProfile(raw);
  clinics.setClinicsFromProfile(raw);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await CacheHelper.init();

  await setupServiceLocator(onNetworkError: _showNetworkError);
  final profileCubit = getIt<ProfileCubit>()..loadFromCache();
  final cachedUser = profileCubit.user;
  if (cachedUser != null) {
    _syncPetsAndClinics(
      cachedUser,
      pets: getIt<PetProvider>(),
      clinics: getIt<ClinicProvider>(),
    );
  }

  timeago.setLocaleMessages('ar', timeago.ArMessages());
  timeago.setLocaleMessages('en', timeago.EnMessages());

  bool onBoardingSeen = CacheHelper.getData(key: 'onBoardingSeen') ?? false;

  final token = getIt<TokenStorage>().accessToken;
  bool isAuth = token != null && token.isNotEmpty;

  String startRoute = '/onboarding';
  if (onBoardingSeen) {
    startRoute = isAuth ? '/home' : '/login';
  }

  // Reload the profile in the background, only when someone is logged in.
  if (isAuth) unawaited(profileCubit.refresh());

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider.value(value: getIt<SessionCubit>()),
        BlocProvider.value(value: getIt<ProfileCubit>()),
        BlocProvider.value(value: getIt<ProfileImagesCubit>()),
        BlocProvider.value(value: getIt<PetActionsCubit>()),
        BlocProvider.value(value: getIt<SettingsCubit>()),
        BlocProvider(
          create: (context) => getIt<ChatCubit>()..connectAppWideRealtime(),
        ),
      ],

      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => getIt<PetProvider>()),
          ChangeNotifierProvider(create: (_) => getIt<ClinicProvider>()),
          ChangeNotifierProvider(create: (_) => getIt<CommunityProvider>()),
          ChangeNotifierProvider(create: (_) => getIt<AppointmentProvider>()),
          ChangeNotifierProvider(create: (_) => getIt<CollarProvider>()),
          ChangeNotifierProvider(create: (_) => getIt<StoreProvider>()),
        ],
        child: RafiqApp(initialRoute: startRoute),
      ),
    ),
  );
}

class RafiqApp extends StatelessWidget {
  final String initialRoute;

  const RafiqApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;

    return MultiBlocListener(
      listeners: [
        BlocListener<SessionCubit, SessionState>(
          listener: (context, state) {
            if (state is! SessionExpired) return;
            final navContext = navigatorKey.currentContext;
            if (navContext == null) {
              context.read<SessionCubit>().reset();
              return;
            }
            showSessionExpiredDialog(navContext);
          },
        ),
        BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (prev, curr) =>
              curr.user != null &&
              (prev.user == null ||
                  !identical(
                    prev.user!.petOwnerDetails,
                    curr.user!.petOwnerDetails,
                  ) ||
                  !identical(
                    prev.user!.doctorDetails,
                    curr.user!.doctorDetails,
                  )),
          listener: (context, state) {
            _syncPetsAndClinics(
              state.user!,
              pets: context.read<PetProvider>(),
              clinics: context.read<ClinicProvider>(),
            );
          },
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(393, 852),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            scaffoldMessengerKey: snackbarKey,
            navigatorKey: navigatorKey,
            scrollBehavior: const MaterialScrollBehavior().copyWith(
              overscroll: false,
            ),
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.0)),
                child: child!,
              );
            },
            debugShowCheckedModeBanner: false,
            title: 'Rafiq - رفيق',
            locale: settings.locale,
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.light(context),
            darkTheme: AppTheme.dark(context),
            themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            initialRoute: initialRoute,
            routes: {
              '/onboarding': (context) => const OnboardingScreen(),
              '/register': (context) => BlocProvider(
                create: (context) => getIt<RegisterCubit>(),
                child: const RegisterScreen(),
              ),
              '/login': (context) => BlocProvider(
                create: (context) => getIt<LoginCubit>(),
                child: const LoginScreen(),
              ),
              '/forget_pass': (context) => BlocProvider(
                create: (context) => getIt<ForgetPasswordCubit>(),
                child: const ForgetPass(),
              ),
              '/add_pet_screen': (context) => const AddPetScreen(),
              '/add_clinic_screen': (context) => const AddClinicScreen(),
              '/home': (context) => const MainLayout(),
              '/notifications': (context) => const NotificationsScreen(),
              '/conversations': (context) => const ConversationsScreen(),
              '/community': (context) => const CommunityScreen(),
              '/clinics': (context) => const ClinicsScreen(),
              '/collar': (context) => const SmartCollarScreen(),
              '/store': (context) => const StoreScreen(),
            },
          );
        },
      ),
    );
  }
}
