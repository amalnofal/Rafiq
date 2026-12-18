import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/features/auth/presentation/cubit/session_cubit/session_cubit.dart';
import 'package:rafiq/features/chat/presentation/cubit/conversations_cubit.dart';
import 'package:rafiq/features/clinics/presentation/cubit/appointments_cubit.dart';
import 'package:rafiq/features/clinics/presentation/cubit/clinic_actions_cubit.dart';
import 'package:rafiq/features/clinics/presentation/cubit/my_clinics_cubit.dart';
import 'package:rafiq/features/collar/presentation/cubit/collar_links_cubit.dart';
import 'package:rafiq/features/community/presentation/cubit/community_cubit.dart';
import 'package:rafiq/features/pets/presentation/cubit/pet_actions_cubit.dart';
import 'package:rafiq/features/pets/presentation/cubit/pets_cubit.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_images_cubit.dart';
import 'package:rafiq/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:rafiq/features/store/presentation/cubit/cart_cubit.dart';

/// The app-wide Cubits. They are singletons in `getIt`: pushed routes cannot
/// see providers below the home route, so anything shared by pushed screens
/// and home widgets lives here. User data is cleared on logout by the
/// session handling in the service locator.
List<BlocProvider> appProviders() => [
  BlocProvider<SessionCubit>.value(value: getIt<SessionCubit>()),
  BlocProvider<ProfileCubit>.value(value: getIt<ProfileCubit>()),
  BlocProvider<ProfileImagesCubit>.value(value: getIt<ProfileImagesCubit>()),
  BlocProvider<PetActionsCubit>.value(value: getIt<PetActionsCubit>()),
  BlocProvider<CollarLinksCubit>.value(value: getIt<CollarLinksCubit>()),
  BlocProvider<PetsCubit>.value(value: getIt<PetsCubit>()),
  BlocProvider<ClinicActionsCubit>.value(value: getIt<ClinicActionsCubit>()),
  BlocProvider<MyClinicsCubit>.value(value: getIt<MyClinicsCubit>()),
  BlocProvider<AppointmentsCubit>.value(value: getIt<AppointmentsCubit>()),
  BlocProvider<CartCubit>.value(value: getIt<CartCubit>()),
  BlocProvider<CommunityCubit>.value(value: getIt<CommunityCubit>()),
  BlocProvider<SettingsCubit>.value(value: getIt<SettingsCubit>()),
  BlocProvider<ConversationsCubit>.value(value: getIt<ConversationsCubit>()),
];
