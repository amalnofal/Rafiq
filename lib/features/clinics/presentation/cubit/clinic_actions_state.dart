part of 'clinic_actions_cubit.dart';

class ClinicActionsState extends Equatable {
  const ClinicActionsState({this.isBusy = false, this.localPhotos = const {}});

  final bool isBusy;

  /// Photos the doctor just picked, by clinic id. Shown at once, because the
  /// server image can take a while (or fail to load).
  final Map<int, File> localPhotos;

  @override
  List<Object?> get props => [isBusy, localPhotos];
}
