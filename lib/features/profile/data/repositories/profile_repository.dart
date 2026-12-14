import 'dart:io';
import 'package:dio/dio.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/community/data/models/post_model.dart';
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
      return json == null ? null : _parseUser(json);
    } catch (_) {
      return null;
    }
  }

  /// Saves [user] as the cached profile.
  Future<void> cacheProfile(UserModel user) => _local.write(_toJson(user));

  /// Fetches my profile, caches it, and returns it. Throws a [Failure].
  Future<UserModel> fetchMyProfile() async {
    try {
      final raw = await _remote.getMyProfile();
      final user = _parseUser(raw);
      await _local.write(_toJson(user));
      return user;
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }

  /// Fetches another user's public profile. Throws a [Failure].
  Future<UserModel> fetchUserProfile(String userId) =>
      _guard(() async => _parseUser(await _remote.getUserProfile(userId)));

  Future<void> followUser(String userId) => _guard(() => _remote.follow(userId));

  Future<void> unfollowUser(String userId) =>
      _guard(() => _remote.unfollow(userId));

  /// Searches users by name (one page). Throws a [Failure].
  Future<List<UserModel>> searchUsers(String query, {int pageNumber = 1}) =>
      _guard(() async {
        final raw = await _remote.searchUsers(query, pageNumber: pageNumber);
        return raw.map(UserModel.fromJson).toList();
      });

  /// Uploads a new profile photo. Throws a [Failure].
  Future<void> uploadProfilePhoto(File file) =>
      _guard(() => _remote.uploadProfilePhoto(file));

  /// Uploads a new cover photo. Throws a [Failure].
  Future<void> uploadCoverPhoto(File file) =>
      _guard(() => _remote.uploadCoverPhoto(file));

  /// Parses a profile and its posts (the posts live in the same json).
  UserModel _parseUser(Map<String, dynamic> json) {
    final user = UserModel.fromJson(json);
    final data = json['data'] ?? json;
    final rawPosts = data['posts'];
    if (rawPosts is! List) return user.copyWith(posts: <PostModel>[]);

    final posts = rawPosts
        .map(
          (p) => PostModel.fromMap(Map<String, dynamic>.from(p as Map))
              .copyWith(user: user),
        )
        .toList();
    return user.copyWith(posts: posts);
  }

  /// Profile json for the cache, including its posts.
  Map<String, dynamic> _toJson(UserModel user) {
    return {
      ...user.toJson(),
      'posts': (user.posts ?? const [])
          .map((p) => PostModel.fromEntity(p).toMap())
          .toList(),
    };
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}
