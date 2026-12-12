part of 'clinic_details_cubit.dart';

class ClinicDetailsState extends Equatable {
  const ClinicDetailsState({this.details, this.isLoading = false});

  /// Full clinic data (with reviews). Null until the first load succeeds.
  final ClinicEntity? details;
  final bool isLoading;

  @override
  List<Object?> get props => [details, isLoading];
}
