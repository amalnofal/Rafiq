part of 'available_slots_cubit.dart';

class AvailableSlotsState extends Equatable {
  const AvailableSlotsState({this.slots = const [], this.isLoading = false});

  final List<String> slots;
  final bool isLoading;

  @override
  List<Object?> get props => [slots, isLoading];
}
