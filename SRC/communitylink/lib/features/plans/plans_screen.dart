import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_banner.dart';
import '../../data/models/models.dart';
import '../../state/app_state.dart';
import '../registrations/registration_form_sheet.dart';
import 'meal_plan_detail_screen.dart';
import 'meal_plan_form_screen.dart';
import 'widgets/plan_card.dart';

enum _PlanFilter { all, upcoming, past }

class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  _PlanFilter _filter = _PlanFilter.all;

  Future<void> _openForm() async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const MealPlanFormScreen()),
    );
  }

  Future<void> _openPlan(MealPlan plan) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MealPlanDetailScreen(planId: plan.id),
      ),
    );
  }

  Future<void> _addRegistration(MealPlan plan) async {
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
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${peopleLabel(draft.headcount)} added.')),
      );
    } catch (exception) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add registration: $exception')),
      );
    }
  }

  List<MealPlan> _filteredPlans(AppState app) {
    final today = dateOnly(DateTime.now());
    final List<MealPlan> items;
    switch (_filter) {
      case _PlanFilter.all:
        items = List.of(app.plans);
        items.sort((a, b) => b.date.compareTo(a.date));
      case _PlanFilter.upcoming:
        items = app.plans
            .where((plan) => !dateOnly(plan.date).isBefore(today))
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
      case _PlanFilter.past:
        items = app.plans
            .where((plan) => dateOnly(plan.date).isBefore(today))
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final plans = _filteredPlans(app);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal plans'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New meal'),
      ),
      body: app.loading && app.plans.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: app.refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
                children: [
                  if (app.error != null) ...[
                    ErrorBanner(
                      message: 'Could not load plans: ${app.error}',
                      onRetry: app.refresh,
                    ),
                    const SizedBox(height: 12),
                  ],
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('All'),
                        selected: _filter == _PlanFilter.all,
                        onSelected: (_) =>
                            setState(() => _filter = _PlanFilter.all),
                      ),
                      ChoiceChip(
                        label: const Text('Upcoming'),
                        selected: _filter == _PlanFilter.upcoming,
                        onSelected: (_) =>
                            setState(() => _filter = _PlanFilter.upcoming),
                      ),
                      ChoiceChip(
                        label: const Text('Past'),
                        selected: _filter == _PlanFilter.past,
                        onSelected: (_) =>
                            setState(() => _filter = _PlanFilter.past),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (plans.isEmpty)
                    EmptyState(
                      icon: app.plans.isEmpty
                          ? Icons.event_note_outlined
                          : Icons.filter_alt_off_outlined,
                      title: app.plans.isEmpty
                          ? 'No meal plans yet'
                          : 'No meals in this filter',
                      message: app.plans.isEmpty
                          ? 'Create a meal plan to track registrations and '
                                'estimate how much to cook.'
                          : 'Try another filter or create a new meal plan.',
                      action: FilledButton.icon(
                        onPressed: _openForm,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Create meal plan'),
                      ),
                    )
                  else
                    for (final plan in plans)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PlanCard(
                          plan: plan,
                          estimate: app.estimateFor(plan),
                          showDate: true,
                          onTap: () => _openPlan(plan),
                          onAddRegistration: () => _addRegistration(plan),
                        ),
                      ),
                ],
              ),
            ),
    );
  }
}
