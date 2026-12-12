part of 'my_clinics_cubit.dart';

class MyClinicsState extends Equatable {
  const MyClinicsState({this.clinics = const []});

  final List<ClinicEntity> clinics;

  @override
  List<Object?> get props => [clinics];
}
