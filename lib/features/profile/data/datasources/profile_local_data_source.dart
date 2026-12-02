import 'dart:convert';
import 'package:rafiq/core/helper/cache_helper.dart';

class ProfileLocalDataSource {
  static const _key = 'userData';

  Map<String, dynamic>? read() {
    final raw = CacheHelper.getData(key: _key);
    if (raw is! String) return null;
    return json.decode(raw) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> userJson) =>
      CacheHelper.saveData(key: _key, value: json.encode(userJson));
}