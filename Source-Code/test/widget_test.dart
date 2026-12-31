import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:skillstreak/app.dart';
import 'package:skillstreak/models/app_data.dart';
import 'package:skillstreak/models/practice_entry.dart';
import 'package:skillstreak/models/skill.dart';
import 'package:skillstreak/services/skill_repository.dart';

void main() {
  testWidgets('A user can add a skill and record a practice session',
      (tester) async {
    final repository = _MemorySkillRepository();
    await tester.pumpWidget(SkillStreakApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('SkillStreak'), findsOneWidget);
    expect(find.text('Add your first skill'), findsOneWidget);

    await tester.tap(find.text('Add your first skill'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add a skill'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Piano');
    await tester.tap(find.text('Add skill').last);
    await tester.pumpAndSettle();

    expect(find.text('Piano'), findsOneWidget);
    expect(repository.data.skills, hasLength(1));

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log practice'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '30');
    await tester.enterText(find.byType(TextFormField).last, 'Scales');
    await tester.tap(find.text('Save practice'));
    await tester.pumpAndSettle();

    expect(repository.data.entries, hasLength(1));
    expect(repository.data.entries.single.durationMinutes, 30);
    expect(repository.data.entries.single.note, 'Scales');
    expect(find.text('1'), findsOneWidget);
    expect(find.text('day streak'), findsOneWidget);

    await tester.tap(find.text('History').last);
    await tester.pumpAndSettle();
    expect(find.text('Practice history'), findsOneWidget);
    expect(find.text('Scales'), findsOneWidget);
  });

  testWidgets('A skill can be renamed and deleted with its practice history',
      (tester) async {
    final repository = _MemorySkillRepository()
      ..data = AppData(
        skills: [
          Skill(
            id: 'piano',
            name: 'Piano',
            category: 'Creative',
            createdAt: DateTime(2026, 12, 1),
          ),
        ],
        entries: [
          PracticeEntry(
            id: 'session-1',
            skillId: 'piano',
            practicedAt: DateTime(2026, 12, 31, 18),
            durationMinutes: 20,
            note: 'Scales',
          ),
        ],
      );
    await tester.pumpWidget(SkillStreakApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('My skills'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Manage Piano'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit skill'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Guitar');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(repository.data.skills.single.name, 'Guitar');
    expect(repository.data.entries, hasLength(1));

    await tester.tap(find.byTooltip('Manage Guitar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete skill'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();

    expect(repository.data.skills, isEmpty);
    expect(repository.data.entries, isEmpty);
  });
}

class _MemorySkillRepository implements SkillRepository {
  AppData data = const AppData.empty();

  @override
  Future<AppData> load() async => data;

  @override
  Future<void> save(AppData data) async {
    this.data = data;
  }
}
