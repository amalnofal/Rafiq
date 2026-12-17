import 'dart:convert';
import 'dart:developer';

import 'package:rafiq/core/helper/cache_helper.dart';
import 'package:rafiq/features/collar/data/models/collar_link_model.dart';
import 'package:rafiq/features/collar/domain/entities/collar_link.dart';

/// The collar links saved on this phone, as a JSON list under
/// `connected_collars`. Pairing is local only (no API for it).
class CollarLinksLocalDataSource {
  static const _key = 'connected_collars';

  List<CollarLink> read() {
    try {
      final saved = CacheHelper.getData(key: _key);
      if (saved == null) return const [];
      return [
        for (final item in jsonDecode(saved) as List)
          CollarLinkModel.tryFromJson(Map<String, dynamic>.from(item as Map)),
      ].whereType<CollarLink>().toList();
    } catch (e) {
      log('[CollarLinks]: reading the saved collars failed: $e');
      return const [];
    }
  }

  Future<void> save(List<CollarLink> links) async {
    await CacheHelper.saveData(
      key: _key,
      value: jsonEncode([
        for (final link in links) CollarLinkModel.fromEntity(link).toJson(),
      ]),
    );
  }
}
