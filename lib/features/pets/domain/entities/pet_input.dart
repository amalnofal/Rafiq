/// The fields the user fills in to add or edit a pet.
class PetInput {
  const PetInput({
    required this.name,
    required this.type,
    required this.gender,
    required this.breed,
    required this.dob,
    required this.weight,
    required this.color,
  });

  final String name;
  final int type;
  final int gender;
  final String breed;
  final DateTime dob;
  final double weight;
  final String color;
}
