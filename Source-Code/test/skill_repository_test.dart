import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skillstreak/models/app_data.dart';
import 'package:skillstreak/models/practice_entry.dart';
import 'package:skillstreak/models/skill.dart';
import 'package:skillstreak/services/skill_repository.dart';

void main() {
  test('SharedPreferences repository round-trips skills and practice', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = SharedPreferencesSkillRepository();
    final practicedAt = DateTime(2026, 12, 31, 17, 30);
    final data = AppData(
      skills: [
        Skill(
          id: 'guitar',
          name: 'Guitar',
          category: 'Creative',
          createdAt: DateTime(2026, 12, 1),
        ),
      ],
      entries: [
        PracticeEntry(
          id: 'session-1',
          skillId: 'guitar',
          practicedAt: practicedAt,
          durationMinutes: 25,
          note: 'Chord changes',
        ),
      ],
    );

    await repository.save(data);
    final loaded = await repository.load();

    expect(loaded.skills.single.name, 'Guitar');
    expect(loaded.entries.single.practicedAt, practicedAt);
    expect(loaded.entries.single.durationMinutes, 25);
    expect(loaded.entries.single.note, 'Chord changes');
  });

  test('Corrupt saved data is reported instead of silently discarded',
      () async {
    SharedPreferences.setMockInitialValues({
      'skillstreak.data.v1': '{',
    });
    final repository = SharedPreferencesSkillRepository();

    await expectLater(repository.load(), throwsFormatException);
  });
}
