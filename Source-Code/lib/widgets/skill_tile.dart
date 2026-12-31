import 'package:material_ui/material_ui.dart';

import '../core/skill_analytics.dart';
import '../models/practice_entry.dart';
import '../models/skill.dart';
import '../theme/app_theme.dart';

class SkillTile extends StatelessWidget {
  const SkillTile({
    required this.skill,
    required this.entries,
    required this.onLog,
    this.onEdit,
    this.onDelete,
    super.key,
  });

  final Skill skill;
  final List<PracticeEntry> entries;
  final VoidCallback onLog;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final skillEntries =
        entries.where((entry) => entry.skillId == skill.id).toList();
    final streak = SkillAnalytics.currentStreak(
      skillEntries,
      today: DateTime.now(),
    );
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                _categoryIcon(skill.category),
                color: colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    skill.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    streak > 0
                        ? '${skill.category}  ·  $streak day streak'
                        : '${skill.category}  ·  Ready when you are',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            if (onEdit != null)
              PopupMenuButton<String>(
                tooltip: 'Manage ${skill.name}',
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit?.call();
                  } else if (value == 'delete') {
                    onDelete?.call();
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit skill'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete skill'),
                  ),
                ],
              )
            else
              IconButton(
                tooltip: 'Log practice for ${skill.name}',
                onPressed: onLog,
                icon: const Icon(Icons.add_circle_outline_rounded),
                color: AppTheme.primary,
              ),
          ],
        ),
      ),
    );
  }
}

IconData _categoryIcon(String category) => switch (category) {
      'Creative' => Icons.palette_outlined,
      'Wellness' => Icons.self_improvement_rounded,
      'Language' => Icons.translate_rounded,
      'Fitness' => Icons.fitness_center_rounded,
      'Technology' => Icons.code_rounded,
      _ => Icons.lightbulb_outline_rounded,
    };
