part of 'profile_images_cubit.dart';

/// The photos the user just picked. They are shown at once, until the
/// server photo is reloaded, so the screen never waits for the upload.
class ProfileImagesState extends Equatable {
  const ProfileImagesState({this.profileImage, this.coverImage});

  final File? profileImage;
  final File? coverImage;

  @override
  List<Object?> get props => [profileImage?.path, coverImage?.path];
}
