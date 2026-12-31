import 'package:material_ui/material_ui.dart';

import '../models/skill.dart';
import '../providers/skill_store.dart';
import '../widgets/practice_entry_sheet.dart';
import '../widgets/skill_form_sheet.dart';
import '../widgets/skill_tile.dart';

class SkillsScreen extends StatelessWidget {
  const SkillsScreen({
    required this.store,
    super.key,
  });

  final SkillStore store;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My skills',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${store.skills.length} ${store.skills.length == 1 ? 'skill' : 'skills'} you are tracking',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filled(
                    tooltip: 'Add a skill',
                    onPressed: () => showSkillFormSheet(context, store),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              if (store.skills.isEmpty)
                _EmptySkills(
                  onAdd: () => showSkillFormSheet(context, store),
                )
              else
                for (final skill in store.skills) ...[
                  SkillTile(
                    skill: skill,
                    entries: store.entries,
                    onLog: () => showPracticeEntrySheet(
                      context,
                      store,
                      initialSkillId: skill.id,
                    ),
                    onEdit: () =>
                        showSkillFormSheet(context, store, skill: skill),
                    onDelete: () => _confirmDelete(context, store, skill),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _confirmDelete(
  BuildContext context,
  SkillStore store,
  Skill skill,
) async {
  final shouldDelete = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete this skill?'),
      content: Text(
        'Deleting ${skill.name} also removes its practice history.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (shouldDelete != true || !context.mounted) {
    return;
  }
  try {
    await store.deleteSkill(skill.id);
  } on Exception catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete skill: $error')),
      );
    }
  }
}

class _EmptySkills extends StatelessWidget {
  const _EmptySkills({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.auto_awesome_outlined, size: 34),
            const SizedBox(height: 12),
            Text(
              'Start with something you care about',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Add your own skill, then record practice whenever you choose.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add a skill'),
            ),
          ],
        ),
      ),
    );
  }
}
