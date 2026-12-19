import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:rafiq/core/helper/cache_helper.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/core/storage/token_storage.dart';
import 'package:rafiq/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:rafiq/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:rafiq/features/auth/domain/repositories/auth_repository.dart';
import 'package:rafiq/features/auth/presentation/cubit/forget_password_cubit/forget_password_cubit.dart';
import 'package:rafiq/features/auth/presentation/cubit/login_cubit/login_cubit.dart';
import 'package:rafiq/features/auth/presentation/cubit/register_cubit/register_cubit.dart';
import 'package:rafiq/features/auth/presentation/cubit/session_cubit/session_cubit.dart';
import 'package:rafiq/features/chat/data/datasources/chat_local_data_source.dart';
import 'package:rafiq/features/chat/data/datasources/chat_realtime_data_source.dart';
import 'package:rafiq/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:rafiq/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:rafiq/features/chat/domain/repositories/chat_repository.dart';
import 'package:rafiq/features/chat/presentation/cubit/chat_messages_cubit.dart';
import 'package:rafiq/features/chat/presentation/cubit/conversations_cubit.dart';
import 'package:rafiq/features/community/data/datasources/comment_remote_data_source.dart';
import 'package:rafiq/features/community/data/datasources/community_local_data_source.dart';
import 'package:rafiq/features/community/data/datasources/post_remote_data_source.dart';
import 'package:rafiq/features/community/data/repositories/comment_repository_impl.dart';
import 'package:rafiq/features/community/data/repositories/post_repository_impl.dart';
import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/community/domain/repositories/comment_repository.dart';
import 'package:rafiq/features/community/domain/repositories/post_repository.dart';
import 'package:rafiq/features/community/presentation/cubit/comments_cubit.dart';
import 'package:rafiq/features/community/presentation/cubit/community_cubit.dart';
import 'package:rafiq/features/community/presentation/cubit/user_search_cubit.dart';
import 'package:rafiq/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:rafiq/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:rafiq/features/profile/data/repositories/profile_repository.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_images_cubit.dart';
import 'package:rafiq/features/profile/presentation/cubit/public_profile_cubit.dart';
import 'package:rafiq/features/settings/data/datasources/account_remote_data_source.dart';
import 'package:rafiq/features/settings/data/datasources/privacy_remote_data_source.dart';
import 'package:rafiq/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:rafiq/features/settings/data/repositories/account_repository_impl.dart';
import 'package:rafiq/features/settings/data/repositories/privacy_repository_impl.dart';
import 'package:rafiq/features/settings/domain/repositories/account_repository.dart';
import 'package:rafiq/features/settings/domain/repositories/privacy_repository.dart';
import 'package:rafiq/features/settings/presentation/cubit/account_info_cubit.dart';
import 'package:rafiq/features/settings/presentation/cubit/change_password_cubit.dart';
import 'package:rafiq/features/settings/presentation/cubit/delete_account_cubit.dart';
import 'package:rafiq/features/settings/presentation/cubit/privacy_settings_cubit.dart';
import 'package:rafiq/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:rafiq/features/pets/data/datasources/pet_remote_data_source.dart';
import 'package:rafiq/features/pets/data/repositories/pet_repository_impl.dart';
import 'package:rafiq/features/pets/domain/repositories/pet_repository.dart';
import 'package:rafiq/features/pets/presentation/cubit/pet_actions_cubit.dart';
import 'package:rafiq/features/pets/presentation/cubit/pet_profile_cubit.dart';
import 'package:rafiq/features/collar/data/datasources/collar_links_local_data_source.dart';
import 'package:rafiq/features/collar/data/datasources/collar_remote_data_source.dart';
import 'package:rafiq/features/collar/data/repositories/collar_repository_impl.dart';
import 'package:rafiq/features/collar/domain/repositories/collar_repository.dart';
import 'package:rafiq/features/collar/presentation/cubit/collar_links_cubit.dart';
import 'package:rafiq/features/collar/presentation/cubit/collar_monitor_cubit.dart';
import 'package:rafiq/features/pets/presentation/cubit/pets_cubit.dart';

import 'package:rafiq/features/clinics/data/datasources/appointment_local_data_source.dart';
import 'package:rafiq/features/clinics/data/datasources/appointment_remote_data_source.dart';
import 'package:rafiq/features/clinics/data/datasources/clinic_local_data_source.dart';
import 'package:rafiq/features/clinics/data/datasources/clinic_remote_data_source.dart';
import 'package:rafiq/features/clinics/data/repositories/appointment_repository_impl.dart';
import 'package:rafiq/features/clinics/data/repositories/clinic_repository_impl.dart';
import 'package:rafiq/features/clinics/domain/repositories/appointment_repository.dart';
import 'package:rafiq/features/clinics/domain/repositories/clinic_repository.dart';
import 'package:rafiq/features/clinics/domain/usecases/check_appointment_conflict.dart';
import 'package:rafiq/features/clinics/domain/usecases/filter_available_slots.dart';
import 'package:rafiq/features/clinics/presentation/cubit/appointments_cubit.dart';
import 'package:rafiq/features/clinics/presentation/cubit/available_slots_cubit.dart';
import 'package:rafiq/features/clinics/presentation/cubit/clinic_actions_cubit.dart';
import 'package:rafiq/features/clinics/presentation/cubit/clinic_details_cubit.dart';
import 'package:rafiq/features/clinics/presentation/cubit/clinics_cubit.dart';
import 'package:rafiq/features/clinics/presentation/cubit/my_clinics_cubit.dart';

import 'package:rafiq/features/store/data/datasources/cart_remote_data_source.dart';
import 'package:rafiq/features/store/data/datasources/order_remote_data_source.dart';
import 'package:rafiq/features/store/data/datasources/product_remote_data_source.dart';
import 'package:rafiq/features/store/data/repositories/order_repository_impl.dart';
import 'package:rafiq/features/store/domain/repositories/order_repository.dart';
import 'package:rafiq/features/store/presentation/cubit/orders_cubit.dart';
import 'package:rafiq/features/store/data/repositories/cart_repository_impl.dart';
import 'package:rafiq/features/store/domain/repositories/cart_repository.dart';
import 'package:rafiq/features/store/presentation/cubit/cart_cubit.dart';
import 'package:rafiq/features/store/data/repositories/product_repository_impl.dart';
import 'package:rafiq/features/store/domain/entities/product_entity.dart';
import 'package:rafiq/features/store/domain/repositories/product_repository.dart';
import 'package:rafiq/features/store/presentation/cubit/product_details_cubit.dart';
import 'package:rafiq/features/store/presentation/cubit/products_cubit.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator({
  required void Function() onNetworkError,
}) async {
  // ---------- Data sources, repositories and app-wide Cubits ----------
  // Lazy singletons live for the whole app. Factories are created per screen.
  getIt.registerLazySingleton(() => PostRemoteDataSource(getIt<Dio>()));
  getIt.registerLazySingleton(() => CommentRemoteDataSource(getIt<Dio>()));
  getIt.registerLazySingleton(() => CommunityLocalDataSource());
  getIt.registerLazySingleton<PostRepository>(
    () => PostRepositoryImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton<CommentRepository>(
    () => CommentRepositoryImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => ChatRemoteDataSource(getIt<Dio>()));
  getIt.registerLazySingleton(() => ChatLocalDataSource());
  getIt.registerLazySingleton(() => ChatRealtimeDataSource(getIt()));
  getIt.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => CollarRemoteDataSource(getIt<Dio>()));
  getIt.registerLazySingleton<CollarRepository>(
    () => CollarRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => TokenStorage());

  getIt.registerLazySingleton(() => AuthRemoteDataSource(getIt()));
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt(), getIt()),
  );

  getIt.registerLazySingleton(() => ProfileRemoteDataSource(getIt<Dio>()));
  getIt.registerLazySingleton(() => ProfileLocalDataSource());
  getIt.registerLazySingleton(() => ProfileRepository(getIt(), getIt()));
  getIt.registerLazySingleton(() => ProfileCubit(getIt()));
  getIt.registerLazySingleton(() => ProfileImagesCubit(getIt(), getIt()));

  getIt.registerLazySingleton(() => PetRemoteDataSource(getIt<Dio>()));
  getIt.registerLazySingleton(() => CollarLinksLocalDataSource());
  getIt.registerLazySingleton(() => CollarLinksCubit(getIt()));
  getIt.registerLazySingleton<PetRepository>(
    () => PetRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => PetActionsCubit(getIt(), getIt()));
  getIt.registerLazySingleton(() => PetsCubit(getIt(), getIt()));
  getIt.registerFactory(() => PetProfileCubit(getIt()));
  getIt.registerFactory(() => CollarMonitorCubit(getIt()));

  getIt.registerLazySingleton(() => ClinicRemoteDataSource(getIt<Dio>()));
  getIt.registerLazySingleton(() => ClinicLocalDataSource());
  getIt.registerLazySingleton<ClinicRepository>(
    () => ClinicRepositoryImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => AppointmentRemoteDataSource(getIt<Dio>()));
  getIt.registerLazySingleton(() => AppointmentLocalDataSource());
  getIt.registerLazySingleton<AppointmentRepository>(
    () => AppointmentRepositoryImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => const CheckAppointmentConflict());
  getIt.registerLazySingleton(() => const FilterAvailableSlots());
  getIt.registerLazySingleton(() => AppointmentsCubit(getIt(), getIt()));
  getIt.registerFactory(() => AvailableSlotsCubit(getIt(), getIt()));
  getIt.registerFactory(() => ClinicsCubit(getIt()));
  getIt.registerLazySingleton(() => ClinicActionsCubit(getIt(), getIt()));
  getIt.registerLazySingleton(() => MyClinicsCubit(getIt()));
  getIt.registerFactoryParam<ClinicDetailsCubit, int, void>(
    (clinicId, _) => ClinicDetailsCubit(getIt(), clinicId: clinicId),
  );

  getIt.registerLazySingleton(() => ProductRemoteDataSource(getIt<Dio>()));
  getIt.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => CartRemoteDataSource(getIt<Dio>()));
  getIt.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(getIt()),
  );
  getIt.registerLazySingleton(() => CartCubit(getIt()));
  getIt.registerLazySingleton(() => OrderRemoteDataSource(getIt<Dio>()));
  getIt.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(getIt()),
  );
  getIt.registerFactoryParam<OrdersCubit, bool, void>(
    (isAdmin, _) => OrdersCubit(getIt(), isAdmin: isAdmin),
  );
  getIt.registerFactory(() => ProductsCubit(getIt()));
  getIt.registerFactoryParam<ProductDetailsCubit, int, ProductEntity?>(
    (productId, initial) => ProductDetailsCubit(
      getIt(),
      productId: productId,
      initial: initial,
    ),
  );

  getIt.registerLazySingleton(() => SettingsLocalDataSource());
  getIt.registerLazySingleton(() => SettingsCubit(getIt()));

  getIt.registerLazySingleton(() => PrivacyRemoteDataSource(getIt<Dio>()));
  getIt.registerLazySingleton<PrivacyRepository>(
    () => PrivacyRepositoryImpl(getIt()),
  );

  getIt.registerLazySingleton(() => AccountRemoteDataSource(getIt<Dio>()));
  getIt.registerLazySingleton<AccountRepository>(
    () => AccountRepositoryImpl(getIt()),
  );

  // ---------- Dio ----------
  getIt.registerLazySingleton<Dio>(
    () => createDio(
      onSessionExpired: () => getIt<SessionCubit>().expire(),
      onNetworkError: onNetworkError,
      tokenStorage: getIt<TokenStorage>(),
    ),
  );

  // ---------- Auth, chat, settings and community Cubits ----------
  getIt.registerFactory(() => ForgetPasswordCubit(getIt()));
  getIt.registerFactory(() => LoginCubit(getIt()));
  getIt.registerFactory(() => RegisterCubit(getIt()));
  getIt.registerLazySingleton(() => ConversationsCubit(getIt()));
  getIt.registerFactoryParam<ChatMessagesCubit, String, void>(
    (otherUserId, _) => ChatMessagesCubit(
      getIt(),
      currentUserId: getIt<ProfileCubit>().user?.id ?? '',
      otherUserId: otherUserId,
    ),
  );
  getIt.registerFactory(
    () => AccountInfoCubit(repository: getIt(), profileCubit: getIt()),
  );
  getIt.registerFactoryParam<PrivacySettingsCubit, SettingsCubit, String>(
    (settingsCubit, userId) => PrivacySettingsCubit(
      repository: getIt(),
      settingsCubit: settingsCubit,
      userId: userId,
    ),
  );
  getIt.registerFactory(() => ChangePasswordCubit(getIt()));
  getIt.registerFactory(() => UserSearchCubit(getIt()));
  getIt.registerLazySingleton(() => CommunityCubit(getIt(), getIt()));
  getIt.registerFactoryParam<CommentsCubit, String, void>(
    (postId, _) => CommentsCubit(getIt(), getIt(), postId: postId),
  );
  getIt.registerFactoryParam<
    PublicProfileCubit,
    String,
    Future<PostEntity?> Function(String)
  >(
    (userId, loadPostDetails) => PublicProfileCubit(
      getIt(),
      userId: userId,
      loadPostDetails: loadPostDetails,
    ),
  );
  getIt.registerFactory(
    () => DeleteAccountCubit(
      getIt(),
      endSession: getIt<SessionCubit>().endSession,
    ),
  );

  getIt.registerLazySingleton(
    () =>
        SessionCubit(clearSession: _clearLocalSession, authRepository: getIt()),
  );
}

// Clears all user data when the session ends (logout, delete, expired).
Future<void> _clearLocalSession() async {
  try {
    // Clear all local data except device preferences (whitelist).
    await CacheHelper.clearSession();
  } catch (e) {
    log('[Session]: clearing the cache failed: $e');
  }
  getIt<ProfileCubit>().clear();
  getIt<ProfileImagesCubit>().clear();
  getIt<ClinicActionsCubit>().clear();
  getIt<AppointmentsCubit>().clear();
  getIt<CartCubit>().clear();
  getIt<CommunityCubit>().clear();
  getIt<CollarLinksCubit>().clear();
  await getIt<ConversationsCubit>().clear();
}
