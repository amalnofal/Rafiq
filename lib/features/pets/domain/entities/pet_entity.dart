/// A pet of the user. Plain data, no JSON and no UI.
class PetEntity {
  const PetEntity({
    required this.id,
    required this.name,
    required this.type,
    required this.gender,
    required this.weight,
    required this.breed,
    required this.color,
    required this.dob,
    this.imageUrl,
    this.collarId,
  });

  final String id;
  final String name;
  final int type;
  final int gender;
  final double weight;
  final String breed;
  final String color;
  final DateTime dob;
  final String? imageUrl;
  final String? collarId;

  bool get hasImage => imageUrl != null && imageUrl!.isNotEmpty;
}
