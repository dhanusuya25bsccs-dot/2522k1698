import '../models/practice_entry.dart';

abstract final class SkillAnalytics {
  static int currentStreak(
    Iterable<PracticeEntry> entries, {
    required DateTime today,
    String? skillId,
  }) {
    final activeDays = entries
        .where((entry) => skillId == null || entry.skillId == skillId)
        .map((entry) => _day(entry.practicedAt))
        .toSet();
    final currentDay = _day(today);
    var cursor = activeDays.contains(currentDay)
        ? currentDay
        : currentDay.subtract(const Duration(days: 1));
    if (!activeDays.contains(cursor)) {
      return 0;
    }
    var streak = 0;
    while (activeDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  static int bestStreak(Iterable<PracticeEntry> entries, {String? skillId}) {
    final activeDays = entries
        .where((entry) => skillId == null || entry.skillId == skillId)
        .map((entry) => _day(entry.practicedAt))
        .toSet()
        .toList()
      ..sort();
    if (activeDays.isEmpty) {
      return 0;
    }

    var best = 1;
    var streak = 1;
    for (var index = 1; index < activeDays.length; index++) {
      if (activeDays[index].difference(activeDays[index - 1]).inDays == 1) {
        streak++;
      } else if (activeDays[index] != activeDays[index - 1]) {
        streak = 1;
      }
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  static DateTime _day(DateTime value) =>
      DateTime.utc(value.year, value.month, value.day);
}
