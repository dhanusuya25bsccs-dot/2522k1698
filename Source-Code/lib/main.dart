import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/skill_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    SkillStreakApp(
      repository: SharedPreferencesSkillRepository(),
    ),
  );
}
