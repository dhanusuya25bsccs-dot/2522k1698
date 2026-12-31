import 'practice_entry.dart';
import 'skill.dart';

class AppData {
  const AppData({
    required this.skills,
    required this.entries,
  });

  const AppData.empty()
      : skills = const [],
        entries = const [];

  final List<Skill> skills;
  final List<PracticeEntry> entries;

  factory AppData.fromJson(Map<String, Object?> json) {
    final skills = json['skills'];
    final entries = json['entries'];
    if (skills is! List<Object?> || entries is! List<Object?>) {
      throw const FormatException('Saved SkillStreak data is invalid.');
    }
    return AppData(
      skills: skills
          .map((item) => Skill.fromJson(_asJsonObject(item)))
          .toList(growable: false),
      entries: entries
          .map((item) => PracticeEntry.fromJson(_asJsonObject(item)))
          .toList(growable: false),
    );
  }

  static Map<String, Object?> _asJsonObject(Object? value) {
    if (value is Map<String, Object?>) {
      return value;
    }
    throw const FormatException('Saved SkillStreak item is invalid.');
  }

  Map<String, Object?> toJson() => {
        'skills': skills.map((skill) => skill.toJson()).toList(),
        'entries': entries.map((entry) => entry.toJson()).toList(),
      };
}
