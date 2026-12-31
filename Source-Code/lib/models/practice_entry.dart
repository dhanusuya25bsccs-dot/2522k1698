class PracticeEntry {
  const PracticeEntry({
    required this.id,
    required this.skillId,
    required this.practicedAt,
    required this.durationMinutes,
    required this.note,
  });

  final String id;
  final String skillId;
  final DateTime practicedAt;
  final int durationMinutes;
  final String note;

  factory PracticeEntry.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final skillId = json['skillId'];
    final practicedAt = json['practicedAt'];
    final durationMinutes = json['durationMinutes'];
    final note = json['note'];
    if (id is! String ||
        skillId is! String ||
        practicedAt is! String ||
        durationMinutes is! int ||
        note is! String) {
      throw const FormatException('Saved practice entry has invalid fields.');
    }
    return PracticeEntry(
      id: id,
      skillId: skillId,
      practicedAt: DateTime.parse(practicedAt),
      durationMinutes: durationMinutes,
      note: note,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'skillId': skillId,
        'practicedAt': practicedAt.toIso8601String(),
        'durationMinutes': durationMinutes,
        'note': note,
      };
}
