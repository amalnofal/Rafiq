import 'dart:developer';
import 'package:material_ui/material_ui.dart';
import 'package:rafiq/core/controller/clinic_provider.dart';
import 'package:rafiq/core/controller/pet_provider.dart';
import 'package:rafiq/core/di/service_locator.dart';
import 'package:rafiq/core/helper/cache_helper.dart';
import 'package:rafiq/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rafiq/features/community/data/models/post_model.dart';

class UserProvider extends ChangeNotifier {
  UserModel? get _user => getIt<ProfileCubit>().user;

  set _user(UserModel? value) {
    if (value != null) getIt<ProfileCubit>().setUser(value);
  }

  UserModel? get user => _user;
  bool get isAuth => _user != null;

  void loadDataFromCache() {
    getIt<ProfileCubit>().loadFromCache();
    final user = _user;
    if (user == null) return;

    _syncPetsAndClinics(user);
    notifyListeners();
    log("[UserProvider]: user and pets loaded from cache");
  }

  /// Reloads the profile. Returns null on success, or an error key.
  Future<String?> loadUserData() async {
    final errorKey = await getIt<ProfileCubit>().refresh();

    notifyListeners();
    return errorKey;
  }

  // Temporary: pets and clinics still come inside the profile response.
  void _syncPetsAndClinics(UserModel user) {
    final raw = user.toJson();
    getIt<PetProvider>().setPetsFromProfile(raw);
    getIt<ClinicProvider>().setClinicsFromProfile(raw);
  }

  Future<void> setUser(UserModel user) async {
    _user = user;
    notifyListeners();
    await _saveDataToPrefs();
  }

  Future<void> logout() async {
    // Clear all local data except device preferences (whitelist).
    await CacheHelper.clearSession();

    getIt<ProfileCubit>().clear();

    notifyListeners();
  }

  void updateUserProfile({
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? photoUrl,
  }) {
    if (_user == null) return;

    _user = _user!.copyWith(
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      photoUrl: photoUrl,
    );

    notifyListeners();
    _saveDataToPrefs();
  }

  Future<void> _saveDataToPrefs() async {
    if (_user == null) return;
    await getIt<ProfileLocalDataSource>().write(_user!.toJson());
  }

  void addPostLocally(PostModel newPost) {
    if (_user != null) {
      final currentPosts = _user!.posts ?? [];
      _user = _user!.copyWith(
        posts: [newPost, ...currentPosts],
        postsCount: _user!.postsCount + 1,
      );
      notifyListeners();
    }
  }

  void removePostLocally(String postId) {
    if (_user?.posts != null) {
      final updatedPosts = List<PostModel>.from(_user!.posts!);

      updatedPosts.removeWhere((p) => p.id == postId);

      _user = _user!.copyWith(
        posts: updatedPosts,
        postsCount: (_user!.postsCount - 1) < 0 ? 0 : (_user!.postsCount - 1),
      );

      notifyListeners();
    }
  }

  void updatePostLocally(PostModel updatedPost) {
    if (_user?.posts != null) {
      final index = _user!.posts!.indexWhere((p) => p.id == updatedPost.id);
      if (index != -1) {
        final updatedPosts = List<PostModel>.from(_user!.posts!);
        updatedPosts[index] = updatedPost;
        _user = _user!.copyWith(posts: updatedPosts);
        notifyListeners();
      }
    }
  }
}
