import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/features/auth/presentation/cubit/forget_password_cubit/forget_password_cubit.dart';
import 'package:rafiq/features/auth/presentation/cubit/login_cubit/login_cubit.dart';
import 'package:rafiq/features/auth/presentation/cubit/register_cubit/register_cubit.dart';
import 'package:rafiq/features/auth/presentation/pages/forget_pass.dart';
import 'package:rafiq/features/auth/presentation/pages/login_screen.dart';
import 'package:rafiq/features/auth/presentation/pages/register_screen.dart';
import 'package:rafiq/features/chat/presentation/screens/conversations_screen.dart';
import 'package:rafiq/features/clinics/presentation/pages/clinics_screen.dart';
import 'package:rafiq/features/collar/presentation/pages/smart_collar_screen.dart';
import 'package:rafiq/features/community/presentation/pages/community_screen.dart';
import 'package:rafiq/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:rafiq/features/profile/presentation/pages/add_clinic_screen.dart';
import 'package:rafiq/features/profile/presentation/pages/add_pet_screen.dart';
import 'package:rafiq/features/store/presentation/pages/store_screen.dart';
import 'package:rafiq/layout/main_layout.dart';

/// The named routes. Auth screens get their own Cubit per visit.
final Map<String, WidgetBuilder> appRoutes = {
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
  '/conversations': (context) => const ConversationsScreen(),
  '/community': (context) => const CommunityScreen(),
  '/clinics': (context) => const ClinicsScreen(),
  '/collar': (context) => const SmartCollarScreen(),
  '/store': (context) => const StoreScreen(),
};
