import 'package:rafiq/features/collar/domain/entities/collar_link.dart';

/// JSON keys are the same as the old saved maps (`id`, `petId`, `lastSync`),
/// so links saved by an older version still load (extra keys are ignored).
class CollarLinkModel extends CollarLink {
  const CollarLinkModel({
    required super.collarId,
    required super.petId,
    required super.linkedAt,
  });

  factory CollarLinkModel.fromEntity(CollarLink link) => CollarLinkModel(
    collarId: link.collarId,
    petId: link.petId,
    linkedAt: link.linkedAt,
  );

  /// Returns null when the map has no collar id or pet id.
  static CollarLinkModel? tryFromJson(Map<String, dynamic> json) {
    final collarId = json['id']?.toString() ?? '';
    final petId = json['petId']?.toString() ?? '';
    if (collarId.isEmpty || petId.isEmpty) return null;

    return CollarLinkModel(
      collarId: collarId,
      petId: petId,
      linkedAt:
          DateTime.tryParse(json['lastSync']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': collarId,
    'petId': petId,
    'lastSync': linkedAt.toIso8601String(),
  };
}
