import 'package:dio/dio.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:rafiq/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';

class ProfileRepository {
  ProfileRepository(this._remote, this._local);

  final ProfileRemoteDataSource _remote;
  final ProfileLocalDataSource _local;

  /// Returns the cached profile, or null if there is none or it is unreadable.
  UserModel? getCachedProfile() {
    try {
      final json = _local.read();
      return json == null ? null : UserModel.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  /// Saves [user] as the cached profile.
  Future<void> cacheProfile(UserModel user) => _local.write(user.toJson());

  /// Fetches my profile, caches it, and returns it. Throws a [Failure].
  Future<UserModel> fetchMyProfile() async {
    try {
      final raw = await _remote.getMyProfile();
      final user = UserModel.fromJson(raw);
      await _local.write(user.toJson());
      return user;
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}