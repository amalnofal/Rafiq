part of 'appointments_cubit.dart';

class AppointmentsState extends Equatable {
  const AppointmentsState({
    this.appointments = const [],
    this.isLoading = false,
    this.errorKey,
  });

  final List<AppointmentEntity> appointments;
  final bool isLoading;

  /// Set when the last load failed and there is nothing to show.
  final String? errorKey;

  @override
  List<Object?> get props => [appointments, isLoading, errorKey];
}
