import 'package:material_ui/material_ui.dart';

import '../models/practice_entry.dart';
import '../providers/skill_store.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    required this.store,
    super.key,
  });

  final SkillStore store;

  @override
  Widget build(BuildContext context) {
    final skillsById = {
      for (final skill in store.skills) skill.id: skill,
    };
    final entries = [...store.entries]
      ..sort((a, b) => b.practicedAt.compareTo(a.practicedAt));

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
            children: [
              Text(
                'Practice history',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Every session you chose to record, all in one place.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 22),
              if (entries.isEmpty)
                const _EmptyHistory()
              else
                for (final group in _groupByDay(entries)) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 8),
                    child: Text(
                      _dayLabel(context, group.date),
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  Card(
                    child: Column(
                      children: [
                        for (var index = 0;
                            index < group.entries.length;
                            index++) ...[
                          _HistoryRow(
                            entry: group.entries[index],
                            skillName: skillsById[group.entries[index].skillId]
                                    ?.name ??
                                'Skill',
                          ),
                          if (index != group.entries.length - 1)
                            const Divider(height: 1, indent: 68),
                        ],
                      ],
                    ),
                  ),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryGroup {
  const _HistoryGroup(this.date, this.entries);

  final DateTime date;
  final List<PracticeEntry> entries;
}

List<_HistoryGroup> _groupByDay(List<PracticeEntry> entries) {
  final groups = <DateTime, List<PracticeEntry>>{};
  for (final entry in entries) {
    final date = DateTime(
      entry.practicedAt.year,
      entry.practicedAt.month,
      entry.practicedAt.day,
    );
    groups.putIfAbsent(date, () => []).add(entry);
  }
  return [
    for (final date in groups.keys.toList()..sort((a, b) => b.compareTo(a)))
      _HistoryGroup(date, groups[date]!),
  ];
}

String _dayLabel(BuildContext context, DateTime day) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  if (day == today) {
    return 'Today';
  }
  if (day == today.subtract(const Duration(days: 1))) {
    return 'Yesterday';
  }
  return MaterialLocalizations.of(context).formatMediumDate(day);
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.entry,
    required this.skillName,
  });

  final PracticeEntry entry;
  final String skillName;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.check_rounded,
              color: Theme.of(context).colorScheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  skillName,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                if (entry.note.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    entry.note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  localizations.formatTimeOfDay(
                    TimeOfDay.fromDateTime(entry.practicedAt),
                  ),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${entry.durationMinutes} min',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.history_rounded, size: 34),
            const SizedBox(height: 12),
            Text(
              'Your sessions will show up here',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'When you log practice, you can look back on it here.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
