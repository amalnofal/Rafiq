import 'dart:convert';
import 'dart:developer';

import 'package:rafiq/core/helper/cache_helper.dart';

/// The collar links saved on this phone (pairing is local only for now,
/// see Phase 7). Stored as a JSON list under `connected_collars`.
class PetCollarLinksLocalDataSource {
  /// Returns `petId -> collarId`.
  Map<String, String> read() {
    try {
      final saved = CacheHelper.getData(key: 'connected_collars');
      if (saved == null) return const {};
      final links = <String, String>{};
      for (final item in jsonDecode(saved) as List) {
        final petId = item['petId'];
        final collarId = item['id'];
        if (petId != null && collarId != null) {
          links[petId.toString()] = collarId.toString();
        }
      }
      return links;
    } catch (e) {
      log('[PetCollarLinks]: reading the saved collars failed: $e');
      return const {};
    }
  }
}
