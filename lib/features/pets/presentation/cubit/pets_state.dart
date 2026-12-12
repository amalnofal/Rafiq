part of 'pets_cubit.dart';

class PetsState extends Equatable {
  const PetsState({this.pets = const []});

  final List<PetModel> pets;

  @override
  List<Object?> get props => [pets];
}
