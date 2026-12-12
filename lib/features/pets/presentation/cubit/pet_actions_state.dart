part of 'pet_actions_cubit.dart';

/// [isBusy] is true while a save or delete is running.
class PetActionsState extends Equatable {
  const PetActionsState({this.isBusy = false});

  final bool isBusy;

  @override
  List<Object?> get props => [isBusy];
}

/// The outcome of adding or editing a pet.
///
/// [saved] is true when the pet exists on the server. [errorKey] is set when
/// something failed. Both can be set: the pet was saved but its photo was not.
class PetSaveResult {
  const PetSaveResult({required this.saved, this.errorKey});

  final bool saved;
  final String? errorKey;
}
