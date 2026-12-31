import 'package:material_ui/material_ui.dart';

import '../core/skill_analytics.dart';
import '../models/practice_entry.dart';
import '../providers/skill_store.dart';
import '../theme/app_theme.dart';
import '../widgets/practice_entry_sheet.dart';
import '../widgets/skill_form_sheet.dart';
import '../widgets/skill_tile.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.store,
    required this.onOpenSkills,
    super.key,
  });

  final SkillStore store;
  final VoidCallback onOpenSkills;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final streak = SkillAnalytics.currentStreak(
      store.entries,
      today: today,
    );
    final best = SkillAnalytics.bestStreak(store.entries);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
            children: [
              _GreetingHeader(today: today),
              const SizedBox(height: 22),
              _StreakCard(
                currentStreak: streak,
                bestStreak: best,
                hasSkills: store.skills.isNotEmpty,
                onAction: () {
                  if (store.skills.isEmpty) {
                    onOpenSkills();
                  } else {
                    showPracticeEntrySheet(context, store);
                  }
                },
              ),
              const SizedBox(height: 24),
              _WeekActivity(entries: store.entries),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Your skills',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onOpenSkills,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text('See all'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (store.skills.isEmpty)
                _EmptySkillsCard(
                  onAdd: () => showSkillFormSheet(context, store),
                )
              else
                for (final skill in store.skills.take(3)) ...[
                  SkillTile(
                    skill: skill,
                    entries: store.entries,
                    onLog: () => showPracticeEntrySheet(
                      context,
                      store,
                      initialSkillId: skill.id,
                    ),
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

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final hour = today.hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 18
            ? 'Good afternoon'
            : 'Good evening';
    final date = MaterialLocalizations.of(context).formatMediumDate(today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.bolt_rounded,
                color: Colors.white,
                size: 23,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'SkillStreak',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          '$greeting.',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          '$date  ·  A little progress adds up.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.currentStreak,
    required this.bestStreak,
    required this.hasSkills,
    required this.onAction,
  });

  final int currentStreak;
  final int bestStreak;
  final bool hasSkills;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final themeColors = Theme.of(context).extension<SkillStreakColors>()!;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: themeColors.hero,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.local_fire_department_rounded,
                color: themeColors.accent,
              ),
              const SizedBox(width: 8),
              Text(
                'YOUR MOMENTUM',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: themeColors.heroMuted,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$currentStreak',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      letterSpacing: -1.5,
                    ),
              ),
              const Padding(
                padding: EdgeInsets.only(left: 9, bottom: 5),
                child: Text(
                  'day streak',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'BEST',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: themeColors.heroMuted,
                          letterSpacing: 1,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$bestStreak days',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            currentStreak == 0
                ? 'Start a streak with one practice session today.'
                : 'You showed up for your skills. Keep it going.',
            style: TextStyle(color: themeColors.heroMuted),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: themeColors.accent,
                foregroundColor: themeColors.hero,
              ),
              icon: Icon(
                hasSkills ? Icons.add_rounded : Icons.auto_awesome_rounded,
              ),
              label: Text(hasSkills ? 'Log practice' : 'Add your first skill'),
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekActivity extends StatelessWidget {
  const _WeekActivity({required this.entries});

  final List<PracticeEntry> entries;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final days = List.generate(
      7,
      (index) => DateTime(today.year, today.month, today.day)
          .subtract(Duration(days: 6 - index)),
    );
    final counts = [
      for (final day in days)
        entries.where((entry) {
          final date = entry.practicedAt;
          return date.year == day.year &&
              date.month == day.month &&
              date.day == day.day;
        }).length,
    ];
    final activeDays = counts.where((count) => count > 0).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 17, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'This week',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                Text(
                  '$activeDays active ${activeDays == 1 ? 'day' : 'days'}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var index = 0; index < days.length; index++)
                  Expanded(
                    child: _ActivityBar(
                      day: days[index],
                      count: counts[index],
                      isToday: index == days.length - 1,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityBar extends StatelessWidget {
  const _ActivityBar({
    required this.day,
    required this.count,
    required this.isToday,
  });

  final DateTime day;
  final int count;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final weekday = MaterialLocalizations.of(context)
        .narrowWeekdays[day.weekday % 7];
    return Column(
      children: [
        Container(
          height: count == 0 ? 8 : 16,
          margin: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: count == 0
                ? colorScheme.surfaceContainerHighest
                : colorScheme.primary,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          weekday,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isToday
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              ),
        ),
      ],
    );
  }
}

class _EmptySkillsCard extends StatelessWidget {
  const _EmptySkillsCard({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.interests_outlined, size: 30),
            const SizedBox(height: 12),
            Text(
              'Make it yours',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 5),
            const Text('Add a skill you want to practice. You set the pace.'),
            const SizedBox(height: 14),
            OutlinedButton.icon(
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
