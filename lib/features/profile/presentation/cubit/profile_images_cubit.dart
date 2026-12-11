import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/features/profile/data/repositories/profile_repository.dart';
import 'package:rafiq/features/profile/presentation/cubit/profile_cubit.dart';

part 'profile_images_state.dart';

/// Uploads my profile and cover photos and keeps the picked files for
/// display. It is app-wide (like [ProfileCubit]) and cleared on logout.
class ProfileImagesCubit extends Cubit<ProfileImagesState> {
  ProfileImagesCubit(this._repository, this._profileCubit)
    : super(const ProfileImagesState());

  final ProfileRepository _repository;
  final ProfileCubit _profileCubit;

  /// Uploads the profile photo. Returns null on success, or an error key.
  Future<String?> uploadProfileImage(File file) async {
    emit(ProfileImagesState(profileImage: file, coverImage: state.coverImage));
    try {
      await _repository.uploadProfilePhoto(file);
    } catch (e) {
      emit(ProfileImagesState(coverImage: state.coverImage));
      return _errorKey(e);
    }
    // If the reload fails we keep the picked file, so the user still sees it.
    final reloadError = await _profileCubit.refresh();
    if (reloadError == null) {
      emit(ProfileImagesState(coverImage: state.coverImage));
    }
    return null;
  }

  /// Uploads the cover photo. Returns null on success, or an error key.
  Future<String?> uploadCoverImage(File file) async {
    emit(ProfileImagesState(profileImage: state.profileImage, coverImage: file));
    try {
      await _repository.uploadCoverPhoto(file);
    } catch (e) {
      emit(ProfileImagesState(profileImage: state.profileImage));
      return _errorKey(e);
    }
    final reloadError = await _profileCubit.refresh();
    if (reloadError == null) {
      emit(ProfileImagesState(profileImage: state.profileImage));
    }
    return null;
  }

  /// Called on logout so the next user never sees these files.
  void clear() => emit(const ProfileImagesState());

  String _errorKey(Object e) => switch (e) {
    NetworkFailure() => 'connectionError',
    BadRequestFailure() => 'imageUpdateFailed',
    UnauthorizedFailure() => 'sessionExpired',
    ServerFailure() => 'serverError',
    _ => 'unexpectedError',
  };

  // Ignore emits after the cubit is closed.
  @override
  void emit(ProfileImagesState state) {
    if (!isClosed) super.emit(state);
  }
}
