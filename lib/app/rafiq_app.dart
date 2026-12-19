import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rafiq/app/app_keys.dart';
import 'package:rafiq/app/app_routes.dart';
import 'package:rafiq/core/theme/app_theme.dart';
import 'package:rafiq/features/auth/presentation/cubit/session_cubit/session_cubit.dart';
import 'package:rafiq/features/auth/presentation/widgets/session_expired_dialog.dart';
import 'package:rafiq/features/chat/presentation/cubit/conversations_cubit.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:rafiq/l10n/app_localizations.dart';

class RafiqApp extends StatelessWidget {
  final String initialRoute;

  const RafiqApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;

    return MultiBlocListener(
      listeners: [
        // Open the chat connection once a user is logged in (login or app start).
        BlocListener<ProfileCubit, ProfileState>(
          listenWhen: (prev, curr) =>
              curr.user != null && prev.user?.id != curr.user?.id,
          listener: (context, _) => context.read<ConversationsCubit>().start(),
        ),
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
                // Follow the system font size, but keep it in a safe range.
                data: MediaQuery.of(context).copyWith(
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(minScaleFactor: 0.9, maxScaleFactor: 1.15),
                ),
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
            routes: appRoutes,
          );
        },
      ),
    );
  }
}
