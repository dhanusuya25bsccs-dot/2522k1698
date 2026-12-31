import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_data.dart';

abstract interface class SkillRepository {
  Future<AppData> load();

  Future<void> save(AppData data);
}

class SkillStreakStorageException implements Exception {
  const SkillStreakStorageException(this.message);

  final String message;

  @override
  String toString() => message;
}

class SharedPreferencesSkillRepository implements SkillRepository {
  static const _storageKey = 'skillstreak.data.v1';

  @override
  Future<AppData> load() async {
    final preferences = await SharedPreferences.getInstance();
    final serialized = preferences.getString(_storageKey);
    if (serialized == null) {
      return const AppData.empty();
    }
    final decoded = jsonDecode(serialized);
    if (decoded is! Map<String, Object?>) {
      throw const FormatException('Saved SkillStreak data is invalid.');
    }
    return AppData.fromJson(decoded);
  }

  @override
  Future<void> save(AppData data) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _storageKey,
      jsonEncode(data.toJson()),
    );
    if (!saved) {
      throw const SkillStreakStorageException(
        'SkillStreak could not save your changes.',
      );
    }
  }
}
