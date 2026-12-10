import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/meal_visuals.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_banner.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models/models.dart';
import '../../state/app_state.dart';
import '../estimate/estimate_service.dart';
import '../ingredients/ingredient_form_sheet.dart';
import '../registrations/registration_form_sheet.dart';
import 'meal_plan_form_screen.dart';
import 'widgets/estimate_card.dart';

class MealPlanDetailScreen extends StatefulWidget {
  const MealPlanDetailScreen({super.key, required this.planId});

  final String planId;

  @override
  State<MealPlanDetailScreen> createState() => _MealPlanDetailScreenState();
}

class _MealPlanDetailScreenState extends State<MealPlanDetailScreen> {
  MealPlan? _plan;
  List<Registration> _registrations = const [];
  List<Ingredient> _ingredients = const [];
  List<AttendanceSample> _history = const [];
  bool _loading = true;
  bool _missing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load({bool showSpinner = true}) async {
    if (showSpinner && mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    final repository = context.read<AppState>().repository;
    try {
      final plan = await repository.getMealPlan(widget.planId);
      if (!mounted) return;
      if (plan == null) {
        setState(() {
          _plan = null;
          _missing = true;
          _loading = false;
        });
        return;
      }
      final registrations = await repository.getRegistrations(plan.id);
      final ingredients = await repository.getIngredients(plan.id);
      final history = await repository.getAttendanceSamples(
        plan.mealType,
        before: plan.date,
      );
      if (!mounted) return;
      setState(() {
        _plan = plan;
        _registrations = registrations;
        _ingredients = ingredients;
        _history = history;
        _loading = false;
        _missing = false;
        _error = null;
      });
    } catch (exception) {
      if (!mounted) return;
      setState(() {
        _error = exception.toString();
        _loading = false;
      });
    }
  }

  Future<void> _editPlan() async {
    final plan = _plan;
    if (plan == null) return;
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => MealPlanFormScreen(plan: plan)),
    );
    if (!mounted) return;
    await _load(showSpinner: false);
  }

  Future<void> _deletePlan() async {
    final plan = _plan;
    if (plan == null) return;
    final confirmed = await _confirm(
      title: 'Delete this meal plan?',
      message:
          'Registrations and ingredients for "${plan.menuName}" will also be '
          'removed. This cannot be undone.',
      confirmLabel: 'Delete',
    );
    if (confirmed != true || !mounted) return;
    final app = context.read<AppState>();
    try {
      await app.deletePlan(plan.id);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (exception) {
      if (!mounted) return;
      _showMessage('Could not delete meal plan: $exception');
    }
  }

  Future<void> _addRegistration() async {
    final plan = _plan;
    if (plan == null) return;
    final draft = await showRegistrationFormSheet(context);
    if (draft == null || !mounted) return;
    final app = context.read<AppState>();
    try {
      await app.addRegistration(
        planId: plan.id,
        name: draft.name,
        headcount: draft.headcount,
        note: draft.note,
      );
      await _load(showSpinner: false);
      if (!mounted) return;
      _showMessage('${peopleLabel(draft.headcount)} added.');
    } catch (exception) {
      if (!mounted) return;
      _showMessage('Could not add registration: $exception');
    }
  }

  Future<void> _editRegistration(Registration registration) async {
    final draft = await showRegistrationFormSheet(
      context,
      existing: registration,
    );
    if (draft == null || !mounted) return;
    final app = context.read<AppState>();
    try {
      await app.updateRegistration(
        registration,
        name: draft.name,
        headcount: draft.headcount,
        note: draft.note,
      );
      await _load(showSpinner: false);
      if (!mounted) return;
      _showMessage('Registration updated.');
    } catch (exception) {
      if (!mounted) return;
      _showMessage('Could not update registration: $exception');
    }
  }

  Future<void> _deleteRegistration(Registration registration) async {
    final confirmed = await _confirm(
      title: 'Remove registration?',
      message:
          '${registration.displayName} '
          '(${peopleLabel(registration.headcount)}) will be removed.',
      confirmLabel: 'Remove',
    );
    if (confirmed != true || !mounted) return;
    final app = context.read<AppState>();
    try {
      await app.deleteRegistration(registration.id);
      await _load(showSpinner: false);
    } catch (exception) {
      if (!mounted) return;
      _showMessage('Could not remove registration: $exception');
    }
  }

  Future<void> _addIngredient() async {
    final plan = _plan;
    if (plan == null) return;
    final estimate = _estimateFor(plan);
    final draft = await showIngredientFormSheet(
      context,
      suggestedServings: estimate.suggestedServings,
    );
    if (draft == null || !mounted) return;
    final app = context.read<AppState>();
    try {
      await app.addIngredient(
        planId: plan.id,
        name: draft.name,
        qtyPerServing: draft.qtyPerServing,
        unit: draft.unit,
      );
      await _load(showSpinner: false);
      if (!mounted) return;
      _showMessage('Ingredient added.');
    } catch (exception) {
      if (!mounted) return;
      _showMessage('Could not add ingredient: $exception');
    }
  }

  Future<void> _editIngredient(Ingredient ingredient) async {
    final plan = _plan;
    if (plan == null) return;
    final estimate = _estimateFor(plan);
    final draft = await showIngredientFormSheet(
      context,
      existing: ingredient,
      suggestedServings: estimate.suggestedServings,
    );
    if (draft == null || !mounted) return;
    final app = context.read<AppState>();
    try {
      await app.updateIngredient(
        ingredient,
        name: draft.name,
        qtyPerServing: draft.qtyPerServing,
        unit: draft.unit,
      );
      await _load(showSpinner: false);
      if (!mounted) return;
      _showMessage('Ingredient updated.');
    } catch (exception) {
      if (!mounted) return;
      _showMessage('Could not update ingredient: $exception');
    }
  }

  Future<void> _deleteIngredient(Ingredient ingredient) async {
    final confirmed = await _confirm(
      title: 'Remove ingredient?',
      message: '${ingredient.name} will be removed from this meal.',
      confirmLabel: 'Remove',
    );
    if (confirmed != true || !mounted) return;
    final app = context.read<AppState>();
    try {
      await app.deleteIngredient(ingredient.id);
      await _load(showSpinner: false);
    } catch (exception) {
      if (!mounted) return;
      _showMessage('Could not remove ingredient: $exception');
    }
  }

  Future<void> _toggleIngredient(Ingredient ingredient, bool checked) async {
    final app = context.read<AppState>();
    try {
      await app.setIngredientChecked(ingredient, checked);
      await _load(showSpinner: false);
    } catch (exception) {
      if (!mounted) return;
      _showMessage('Could not update ingredient: $exception');
    }
  }

  Future<void> _recordActual() async {
    final plan = _plan;
    if (plan == null) return;
    final result = await showDialog<int>(
      context: context,
      builder: (_) => _ActualCountDialog(
        initialValue: plan.actualCount ?? plan.registeredCount,
      ),
    );
    if (result == null || !mounted) return;
    final app = context.read<AppState>();
    try {
      await app.recordActual(plan.id, result);
      await _load(showSpinner: false);
      if (!mounted) return;
      _showMessage('Actual attendance saved.');
    } catch (exception) {
      if (!mounted) return;
      _showMessage('Could not save attendance: $exception');
    }
  }

  EstimateResult _estimateFor(MealPlan plan) {
    return EstimateService.calculate(
      registered: plan.registeredCount,
      history: _history,
      bufferPercent: context.read<AppState>().bufferPercent,
    );
  }

  Future<bool?> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal details'),
        actions: [
          if (plan != null) ...[
            IconButton(
              onPressed: _editPlan,
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit meal plan',
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'delete') _deletePlan();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete meal plan'),
                ),
              ],
            ),
          ],
        ],
      ),
      body: _buildBody(context, plan),
    );
  }

  Widget _buildBody(BuildContext context, MealPlan? plan) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_missing || plan == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: EmptyState(
            icon: Icons.no_meals_rounded,
            title: 'Meal plan not found',
            message: 'It may have been deleted from this device.',
            action: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Go back'),
            ),
          ),
        ),
      );
    }

    final app = context.watch<AppState>();
    final estimate = EstimateService.calculate(
      registered: plan.registeredCount,
      history: _history,
      bufferPercent: app.bufferPercent,
    );

    return RefreshIndicator(
      onRefresh: () => _load(showSpinner: false),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          if (_error != null) ...[
            ErrorBanner(
              message: 'Could not refresh: $_error',
              onRetry: () => _load(showSpinner: false),
            ),
            const SizedBox(height: 12),
          ],
          _HeaderCard(plan: plan),
          const SizedBox(height: 14),
          EstimateCard(estimate: estimate),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Registrations',
            subtitle: peopleLabel(plan.registeredCount),
            trailing: TextButton.icon(
              onPressed: _addRegistration,
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
              label: const Text('Add'),
            ),
          ),
          const SizedBox(height: 10),
          if (_registrations.isEmpty)
            EmptyState(
              compact: true,
              icon: Icons.groups_2_outlined,
              title: 'No registrations yet',
              message:
                  'Add a person or group so this meal has a starting headcount.',
              action: FilledButton.tonalIcon(
                onPressed: _addRegistration,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add registration'),
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < _registrations.length; i++) ...[
                    _RegistrationTile(
                      registration: _registrations[i],
                      onEdit: () => _editRegistration(_registrations[i]),
                      onDelete: () => _deleteRegistration(_registrations[i]),
                    ),
                    if (i < _registrations.length - 1)
                      const Divider(height: 1, indent: 72),
                  ],
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                    child: Row(
                      children: [
                        Text(
                          'Total registered',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const Spacer(),
                        Text(
                          peopleLabel(plan.registeredCount),
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Ingredients',
            subtitle: 'For ~${estimate.suggestedServings} meals',
            trailing: TextButton.icon(
              onPressed: _addIngredient,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add'),
            ),
          ),
          const SizedBox(height: 10),
          if (_ingredients.isEmpty)
            EmptyState(
              compact: true,
              icon: Icons.eco_outlined,
              title: 'No ingredients yet',
              message:
                  'Add quantities per meal and they will scale with the '
                  'suggested quantity.',
              action: FilledButton.tonalIcon(
                onPressed: _addIngredient,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add ingredient'),
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < _ingredients.length; i++) ...[
                    _IngredientTile(
                      ingredient: _ingredients[i],
                      servings: estimate.suggestedServings,
                      onToggle: (value) =>
                          _toggleIngredient(_ingredients[i], value),
                      onEdit: () => _editIngredient(_ingredients[i]),
                      onDelete: () => _deleteIngredient(_ingredients[i]),
                    ),
                    if (i < _ingredients.length - 1)
                      const Divider(height: 1, indent: 16),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'Actual attendance',
            subtitle: 'Feeds the next estimate',
          ),
          const SizedBox(height: 10),
          _ActualAttendanceCard(
            plan: plan,
            onRecord: _recordActual,
          ),
          const SizedBox(height: 26),
          Center(
            child: Text(
              'All data is stored on this device.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.plan});

  final MealPlan plan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final status = plan.hasActual
        ? 'Completed'
        : plan.isToday
        ? 'Today'
        : plan.isPast
        ? 'Past'
        : 'Upcoming';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                MealTypeBadge(type: plan.mealType),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: plan.isToday
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    status,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: plan.isToday
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              plan.menuName,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              fullDate(plan.date),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (plan.notes.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  plan.notes,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RegistrationTile extends StatelessWidget {
  const _RegistrationTile({
    required this.registration,
    required this.onEdit,
    required this.onDelete,
  });

  final Registration registration;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initial = registration.displayName.trim().isEmpty
        ? 'G'
        : registration.displayName.trim().characters.first.toUpperCase();

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: scheme.secondaryContainer,
        foregroundColor: scheme.onSecondaryContainer,
        child: Text(
          initial,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      title: Text(
        registration.displayName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        registration.note.trim().isEmpty
            ? peopleLabel(registration.headcount)
            : '${peopleLabel(registration.headcount)} • '
                  '${registration.note}',
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'edit') {
            onEdit();
          } else if (value == 'delete') {
            onDelete();
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'edit', child: Text('Edit')),
          PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
    );
  }
}

class _IngredientTile extends StatelessWidget {
  const _IngredientTile({
    required this.ingredient,
    required this.servings,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Ingredient ingredient;
  final int servings;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = ingredient.totalFor(servings);
    final unit = ingredient.unit.trim();
    final perMeal =
        '${formatQuantity(ingredient.qtyPerServing)} ${unit.isEmpty ? '' : unit}';
    final totalLabel = servings > 0
        ? '${formatQuantity(total)} ${unit.isEmpty ? '' : unit}'
        : 'per meal';

    return ListTile(
      leading: Checkbox(
        value: ingredient.checked,
        onChanged: (value) => onToggle(value ?? false),
      ),
      title: Text(
        ingredient.name,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          decoration: ingredient.checked ? TextDecoration.lineThrough : null,
          color: ingredient.checked ? scheme.onSurfaceVariant : null,
        ),
      ),
      subtitle: Text(
        '${perMeal.trim()} per meal • ${totalLabel.trim()} total',
        style: theme.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'edit') {
            onEdit();
          } else if (value == 'delete') {
            onDelete();
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: 'edit', child: Text('Edit')),
          PopupMenuItem(value: 'delete', child: Text('Delete')),
        ],
      ),
    );
  }
}

class _ActualAttendanceCard extends StatelessWidget {
  const _ActualAttendanceCard({
    required this.plan,
    required this.onRecord,
  });

  final MealPlan plan;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final canRecord =
        !dateOnly(plan.date).isAfter(dateOnly(DateTime.now()));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: plan.hasActual
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${plan.actualCount}',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'meals served',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      if (plan.turnout != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.tertiaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${(plan.turnout! * 100).round()}% turnout',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onTertiaryContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Registered at the time: '
                    '${plan.registeredSnapshot ?? 0} people',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: onRecord,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Update actual count'),
                  ),
                ],
              )
            : canRecord
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Record how many meals were served after service. '
                    'This improves the next estimate.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.tonalIcon(
                    onPressed: onRecord,
                    icon: const Icon(Icons.checklist_rounded, size: 18),
                    label: const Text('Record actual count'),
                  ),
                ],
              )
            : Text(
                'You can record attendance after ${monthDay(plan.date)}.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
      ),
    );
  }
}

class _ActualCountDialog extends StatefulWidget {
  const _ActualCountDialog({required this.initialValue});

  final int initialValue;

  @override
  State<_ActualCountDialog> createState() => _ActualCountDialogState();
}

class _ActualCountDialogState extends State<_ActualCountDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null || parsed < 0) {
      setState(() => _error = 'Enter a whole number of 0 or more');
      return;
    }
    if (parsed > 100000) {
      setState(() => _error = 'That number looks too large');
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Actual meals served'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Count the meals that were actually served, including walk-ins.',
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Meals served',
              errorText: _error,
            ),
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
