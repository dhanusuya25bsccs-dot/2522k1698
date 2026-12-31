import 'package:flutter_test/flutter_test.dart';
import 'package:skillstreak/core/skill_analytics.dart';
import 'package:skillstreak/models/practice_entry.dart';

void main() {
  final today = DateTime(2026, 12, 31);

  PracticeEntry entry(int day, {String skillId = 'piano'}) => PracticeEntry(
        id: '$skillId-$day',
        skillId: skillId,
        practicedAt: DateTime(2026, 12, day, 18),
        durationMinutes: 20,
        note: '',
      );

  test('current streak counts consecutive days and tolerates multiple logs', () {
    expect(
      SkillAnalytics.currentStreak(
        [entry(31), entry(31), entry(30), entry(29)],
        today: today,
      ),
      3,
    );
  });

  test('current streak carries yesterday forward but resets after a gap', () {
    expect(
      SkillAnalytics.currentStreak([entry(30)], today: today),
      1,
    );
    expect(
      SkillAnalytics.currentStreak([entry(28)], today: today),
      0,
    );
  });

  test('streak analytics can be scoped to one skill', () {
    expect(
      SkillAnalytics.bestStreak(
        [entry(29), entry(30), entry(31, skillId: 'drawing')],
        skillId: 'piano',
      ),
      2,
    );
  });

  test('streaks continue across month and year boundaries', () {
    final yearEnd = PracticeEntry(
      id: 'year-end',
      skillId: 'piano',
      practicedAt: DateTime(2026, 12, 31, 18),
      durationMinutes: 20,
      note: '',
    );
    final newYear = PracticeEntry(
      id: 'new-year',
      skillId: 'piano',
      practicedAt: DateTime(2027, 1, 1, 18),
      durationMinutes: 20,
      note: '',
    );

    expect(
      SkillAnalytics.currentStreak([yearEnd, newYear], today: newYear.practicedAt),
      2,
    );
    expect(SkillAnalytics.bestStreak([yearEnd, newYear]), 2);
  });
}
