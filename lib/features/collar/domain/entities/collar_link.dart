/// A collar linked to a pet on this phone. Plain data, no JSON and no UI.
/// The link is local only: there is no pairing endpoint in the API. The pet's
/// name and photo are not copied here: screens read them from the live pet.
class CollarLink {
  const CollarLink({
    required this.collarId,
    required this.petId,
    required this.linkedAt,
  });

  final String collarId;
  final String petId;
  final DateTime linkedAt;
}
