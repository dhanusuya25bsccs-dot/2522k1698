import 'package:flutter/foundation.dart';

import '../models/app_data.dart';
import '../models/practice_entry.dart';
import '../models/skill.dart';
import '../services/skill_repository.dart';

class SkillStore extends ChangeNotifier {
  SkillStore(this._repository);

  final SkillRepository _repository;
  AppData? _data;
  Object? _loadError;
  bool _isLoading = true;

  bool get isLoading => _isLoading;
  Object? get loadError => _loadError;
  List<Skill> get skills => _data?.skills ?? const [];
  List<PracticeEntry> get entries => _data?.entries ?? const [];

  Future<void> load() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();
    try {
      _data = await _repository.load();
    } on Exception catch (error) {
      _loadError = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveSkill({
    String? id,
    required String name,
    required String category,
  }) async {
    final current = _requireData();
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'A skill name is required.');
    }
    final existing = id == null
        ? null
        : current.skills.where((skill) => skill.id == id).firstOrNull;
    if (id != null && existing == null) {
      throw StateError('The skill you are editing no longer exists.');
    }

    final skill = Skill(
      id: id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: normalizedName,
      category: category,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );
    final updatedSkills = [
      for (final item in current.skills)
        if (item.id != skill.id) item,
      skill,
    ];
    await _persist(
      AppData(
        skills: updatedSkills,
        entries: current.entries,
      ),
    );
  }

  Future<void> deleteSkill(String id) async {
    final current = _requireData();
    final updated = AppData(
      skills: current.skills.where((skill) => skill.id != id).toList(),
      entries: current.entries
          .where((entry) => entry.skillId != id)
          .toList(),
    );
    await _persist(updated);
  }

  Future<void> logPractice({
    required String skillId,
    required int durationMinutes,
    required String note,
  }) async {
    final current = _requireData();
    if (!current.skills.any((skill) => skill.id == skillId)) {
      throw StateError('Choose a skill before logging practice.');
    }
    if (durationMinutes < 1 || durationMinutes > 1440) {
      throw ArgumentError.value(
        durationMinutes,
        'durationMinutes',
        'Practice duration must be between 1 and 1440 minutes.',
      );
    }
    final now = DateTime.now();
    final entry = PracticeEntry(
      id: now.microsecondsSinceEpoch.toString(),
      skillId: skillId,
      practicedAt: now,
      durationMinutes: durationMinutes,
      note: note.trim(),
    );
    await _persist(
      AppData(
        skills: current.skills,
        entries: [entry, ...current.entries],
      ),
    );
  }

  Future<void> _persist(AppData updated) async {
    await _repository.save(updated);
    _data = updated;
    notifyListeners();
  }

  AppData _requireData() {
    final data = _data;
    if (data == null) {
      throw StateError('SkillStreak data is not available yet.');
    }
    return data;
  }
}
