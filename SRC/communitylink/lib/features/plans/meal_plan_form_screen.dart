import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/dates.dart';
import '../../core/meal_visuals.dart';
import '../../data/models/models.dart';
import '../../state/app_state.dart';

class MealPlanFormScreen extends StatefulWidget {
  const MealPlanFormScreen({super.key, this.plan});

  final MealPlan? plan;

  @override
  State<MealPlanFormScreen> createState() => _MealPlanFormScreenState();
}

class _MealPlanFormScreenState extends State<MealPlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _menuController;
  late final TextEditingController _notesController;
  late DateTime _date;
  late MealType _mealType;
  bool _saving = false;

  bool get _isEditing => widget.plan != null;

  @override
  void initState() {
    super.initState();
    final plan = widget.plan;
    _menuController = TextEditingController(text: plan?.menuName ?? '');
    _notesController = TextEditingController(text: plan?.notes ?? '');
    _date = dateOnly(plan?.date ?? DateTime.now());
    _mealType = plan?.mealType ?? MealType.lunch;
  }

  @override
  void dispose() {
    _menuController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 3, 12, 31),
      helpText: 'Select meal date',
    );
    if (picked != null) {
      setState(() => _date = dateOnly(picked));
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final existing = widget.plan;
    final plan = MealPlan(
      id: existing?.id ?? const Uuid().v4(),
      date: _date,
      mealType: _mealType,
      menuName: _menuController.text.trim(),
      notes: _notesController.text.trim(),
      actualCount: existing?.actualCount,
      registeredSnapshot: existing?.registeredSnapshot,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
      registeredCount: existing?.registeredCount ?? 0,
    );

    try {
      await context.read<AppState>().savePlan(plan, isNew: existing == null);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (exception) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save meal plan: $exception')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit meal plan' : 'New meal plan'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Card(
              child: InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.calendar_month_rounded,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Meal date',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              fullDate(_date),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.edit_calendar_outlined,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Meal type',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: MealType.values
                  .map(
                    (type) => ChoiceChip(
                      avatar: Icon(mealTypeIcon(type), size: 18),
                      label: Text(type.label),
                      selected: _mealType == type,
                      onSelected: (_) => setState(() => _mealType = type),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _menuController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Menu',
                hintText: 'e.g. Rice, sambar & vegetable poriyal',
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? 'Enter what will be served'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Walk-in buffer, dietary notes, kitchen reminders',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Save the meal plan first, then add registrations and '
                      'ingredients from the meal details screen.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(_isEditing ? 'Save changes' : 'Create meal plan'),
            ),
          ],
        ),
      ),
    );
  }
}
