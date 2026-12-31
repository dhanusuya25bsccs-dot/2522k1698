import 'package:material_ui/material_ui.dart';

import 'providers/skill_store.dart';
import 'screens/dashboard_screen.dart';
import 'screens/history_screen.dart';
import 'screens/skills_screen.dart';
import 'services/skill_repository.dart';
import 'theme/app_theme.dart';

class SkillStreakApp extends StatefulWidget {
  const SkillStreakApp({
    required this.repository,
    super.key,
  });

  final SkillRepository repository;

  @override
  State<SkillStreakApp> createState() => _SkillStreakAppState();
}

class _SkillStreakAppState extends State<SkillStreakApp> {
  late final SkillStore _store = SkillStore(widget.repository)..load();
  int _selectedIndex = 0;

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkillStreak',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: AnimatedBuilder(
        animation: _store,
        builder: (context, _) {
          if (_store.isLoading) {
            return const _LoadingScreen();
          }
          if (_store.loadError != null) {
            return _LoadErrorScreen(
              error: _store.loadError!,
              onRetry: _store.load,
            );
          }

          final destinations = <Widget>[
            DashboardScreen(
              store: _store,
              onOpenSkills: () => setState(() => _selectedIndex = 1),
            ),
            SkillsScreen(store: _store),
            HistoryScreen(store: _store),
          ];

          return Scaffold(
            body: IndexedStack(
              index: _selectedIndex,
              children: destinations,
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() => _selectedIndex = index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: 'Today',
                ),
                NavigationDestination(
                  icon: Icon(Icons.auto_awesome_outlined),
                  selectedIcon: Icon(Icons.auto_awesome),
                  label: 'My skills',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history_rounded),
                  selectedIcon: Icon(Icons.history),
                  label: 'History',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _LoadErrorScreen extends StatelessWidget {
  const _LoadErrorScreen({
    required this.error,
    required this.onRetry,
  });

  final Object error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 40),
              const SizedBox(height: 16),
              Text(
                'Your saved data could not be opened.',
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                '$error',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
