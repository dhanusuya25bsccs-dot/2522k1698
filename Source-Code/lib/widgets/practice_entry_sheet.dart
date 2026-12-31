import 'package:material_ui/material_ui.dart';

import '../providers/skill_store.dart';

Future<void> showPracticeEntrySheet(
  BuildContext context,
  SkillStore store, {
  String? initialSkillId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _PracticeEntrySheet(
      store: store,
      initialSkillId: initialSkillId,
    ),
  );
}

class _PracticeEntrySheet extends StatefulWidget {
  const _PracticeEntrySheet({
    required this.store,
    this.initialSkillId,
  });

  final SkillStore store;
  final String? initialSkillId;

  @override
  State<_PracticeEntrySheet> createState() => _PracticeEntrySheetState();
}

class _PracticeEntrySheetState extends State<_PracticeEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  final _minutesController = TextEditingController(text: '20');
  final _noteController = TextEditingController();
  String? _skillId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _skillId = widget.initialSkillId ?? widget.store.skills.firstOrNull?.id;
  }

  @override
  void dispose() {
    _minutesController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _skillId == null) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      await widget.store.logPractice(
        skillId: _skillId!,
        durationMinutes: int.parse(_minutesController.text),
        note: _noteController.text,
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on Exception catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not log practice: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(22, 14, 22, 22 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Log practice',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              const Text('Record what you practiced today.'),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: _skillId,
                decoration: const InputDecoration(
                  labelText: 'Skill',
                  prefixIcon: Icon(Icons.auto_awesome_outlined),
                ),
                items: [
                  for (final skill in widget.store.skills)
                    DropdownMenuItem(
                      value: skill.id,
                      child: Text(skill.name),
                    ),
                ],
                onChanged: (value) => setState(() => _skillId = value),
                validator: (value) =>
                    value == null ? 'Choose a skill to continue.' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _minutesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Practice time',
                  suffixText: 'minutes',
                  prefixIcon: Icon(Icons.timer_outlined),
                ),
                validator: (value) {
                  final minutes = int.tryParse(value ?? '');
                  if (minutes == null || minutes < 1 || minutes > 1440) {
                    return 'Enter a duration from 1 to 1440 minutes.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _noteController,
                maxLength: 160,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'What did you work on?',
                  prefixIcon: Icon(Icons.edit_note_rounded),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSaving ? null : _save,
                  child: Text(_isSaving ? 'Saving...' : 'Save practice'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
