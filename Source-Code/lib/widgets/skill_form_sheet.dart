import 'package:material_ui/material_ui.dart';

import '../models/skill.dart';
import '../providers/skill_store.dart';

const _skillCategories = [
  'Creative',
  'Wellness',
  'Language',
  'Fitness',
  'Technology',
  'Other',
];

Future<void> showSkillFormSheet(
  BuildContext context,
  SkillStore store, {
  Skill? skill,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => _SkillFormSheet(
      store: store,
      skill: skill,
    ),
  );
}

class _SkillFormSheet extends StatefulWidget {
  const _SkillFormSheet({
    required this.store,
    this.skill,
  });

  final SkillStore store;
  final Skill? skill;

  @override
  State<_SkillFormSheet> createState() => _SkillFormSheetState();
}

class _SkillFormSheetState extends State<_SkillFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _category;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.skill?.name);
    _category = widget.skill?.category ?? _skillCategories.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isSaving = true);
    try {
      await widget.store.saveSkill(
        id: widget.skill?.id,
        name: _nameController.text,
        category: _category,
      );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on Exception catch (error) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save skill: $error')),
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
                widget.skill == null ? 'Add a skill' : 'Edit skill',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              const Text('Choose what you want to track. You decide the goal.'),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                autofocus: true,
                maxLength: 40,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Skill name',
                  hintText: 'e.g. Guitar, running, Japanese',
                  prefixIcon: Icon(Icons.auto_awesome_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a name for this skill.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Text(
                'Category',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final category in _skillCategories)
                    ChoiceChip(
                      label: Text(category),
                      selected: category == _category,
                      onSelected: (_) => setState(() => _category = category),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _isSaving ? null : _save,
                  child: Text(
                    _isSaving
                        ? 'Saving...'
                        : widget.skill == null
                            ? 'Add skill'
                            : 'Save changes',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
