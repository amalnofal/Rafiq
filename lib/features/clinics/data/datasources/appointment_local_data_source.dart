import 'dart:convert';
import 'dart:developer';

import 'package:rafiq/core/helper/cache_helper.dart';

/// Keeps the last "my appointments" response as raw JSON, so it is parsed
/// with the same code as a server response.
class AppointmentLocalDataSource {
  static const _key = 'appointments_list_cache';

  Future<void> saveAppointments(List<Map<String, dynamic>> rawItems) =>
      CacheHelper.saveData(key: _key, value: jsonEncode(rawItems));

  List<Map<String, dynamic>>? readAppointments() {
    final cached = CacheHelper.getData(key: _key);
    if (cached is! String) return null;
    try {
      final decoded = jsonDecode(cached) as List;
      return decoded
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      log('[AppointmentLocalDataSource]: bad cache: $e');
      return null;
    }
  }
}
