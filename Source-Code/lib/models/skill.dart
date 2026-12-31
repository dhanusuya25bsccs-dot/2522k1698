class Skill {
  const Skill({
    required this.id,
    required this.name,
    required this.category,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String category;
  final DateTime createdAt;

  factory Skill.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final name = json['name'];
    final category = json['category'];
    final createdAt = json['createdAt'];
    if (id is! String ||
        name is! String ||
        category is! String ||
        createdAt is! String) {
      throw const FormatException('Saved skill has invalid fields.');
    }
    return Skill(
      id: id,
      name: name,
      category: category,
      createdAt: DateTime.parse(createdAt),
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'createdAt': createdAt.toIso8601String(),
      };
}
