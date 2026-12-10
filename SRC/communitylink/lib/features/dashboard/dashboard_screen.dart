import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_banner.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models/models.dart';
import '../../state/app_state.dart';
import '../plans/meal_plan_detail_screen.dart';
import '../plans/meal_plan_form_screen.dart';
import '../plans/widgets/plan_card.dart';
import '../registrations/registration_form_sheet.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _openNewPlan(BuildContext context) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const MealPlanFormScreen()),
    );
  }

  Future<void> _openPlan(BuildContext context, MealPlan plan) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => MealPlanDetailScreen(planId: plan.id),
      ),
    );
  }

  Future<void> _addRegistration(BuildContext context, MealPlan plan) async {
    final draft = await showRegistrationFormSheet(context);
    if (draft == null || !context.mounted) return;
    final app = context.read<AppState>();
    try {
      await app.addRegistration(
        planId: plan.id,
        name: draft.name,
        headcount: draft.headcount,
        note: draft.note,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${peopleLabel(draft.headcount)} added.')),
      );
    } catch (exception) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add registration: $exception')),
      );
    }
  }

  Future<void> _loadSamples(BuildContext context) async {
    final app = context.read<AppState>();
    try {
      final seeded = await app.seedDemoData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            seeded
                ? 'Sample meals loaded.'
                : 'Sample data is only available when there are no plans.',
          ),
        ),
      );
    } catch (exception) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load sample data: $exception')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final theme = Theme.of(context);
    final today = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CommunityLink',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            Text(
              prettyDate(today),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => context.read<AppState>().refresh(),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: app.loading && app.plans.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => app.refresh(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
                children: [
                  if (app.error != null) ...[
                    ErrorBanner(
                      message: 'Could not load data: ${app.error}',
                      onRetry: app.refresh,
                    ),
                    const SizedBox(height: 12),
                  ],
                  const _HeroCard(),
                  const SizedBox(height: 16),
                  _SummaryRow(app: app),
                  const SizedBox(height: 24),
                  SectionHeader(
                    title: "Today's meals",
                    subtitle: app.todayPlans.isEmpty
                        ? 'No meals planned for today'
                        : peopleLabel(
                            app.todayPlans.fold<int>(
                              0,
                              (sum, plan) => sum + plan.registeredCount,
                            ),
                          ),
                    trailing: TextButton.icon(
                      onPressed: () => _openNewPlan(context),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('New'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (app.todayPlans.isEmpty)
                    EmptyState(
                      icon: Icons.restaurant_rounded,
                      title: app.plans.isEmpty
                          ? 'Plan your first community meal'
                          : 'Nothing planned for today',
                      message: app.plans.isEmpty
                          ? 'Add a meal, register how many people are coming, '
                                'and CommunityLink will suggest how much to cook.'
                          : 'Create a meal plan for today, or review the '
                                'upcoming plans below.',
                      action: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _openNewPlan(context),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text('Create meal plan'),
                          ),
                          if (app.plans.isEmpty)
                            TextButton(
                              onPressed: () => _loadSamples(context),
                              child: const Text('Load sample data'),
                            ),
                        ],
                      ),
                    )
                  else
                    for (final plan in app.todayPlans)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PlanCard(
                          plan: plan,
                          estimate: app.estimateFor(plan),
                          onTap: () => _openPlan(context, plan),
                          onAddRegistration: () =>
                              _addRegistration(context, plan),
                        ),
                      ),
                  if (app.upcomingPlans.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const SectionHeader(
                      title: 'Coming up',
                      subtitle: 'Next 7 days',
                    ),
                    const SizedBox(height: 10),
                    for (final plan in app.upcomingPlans)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: PlanCard(
                          plan: plan,
                          estimate: app.estimateFor(plan),
                          showDate: true,
                          onTap: () => _openPlan(context, plan),
                          onAddRegistration: () =>
                              _addRegistration(context, plan),
                        ),
                      ),
                  ],
                  const SizedBox(height: 8),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          size: 14,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Works offline. Data stays on this device.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final gradientEnd = Color.lerp(scheme.primary, scheme.tertiary, 0.4)!;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, gradientEnd],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: scheme.onPrimary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.soup_kitchen_rounded,
                  color: scheme.onPrimary,
                  size: 22,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: scheme.onPrimary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.wifi_off_rounded,
                      size: 14,
                      color: scheme.onPrimary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Offline ready',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Cook the right amount.',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: scheme.onPrimary,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Estimate meals from registrations, past attendance and a '
            'safety buffer.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimary.withValues(alpha: 0.85),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.app});

  final AppState app;

  @override
  Widget build(BuildContext context) {
    final registered = app.todayPlans.fold<int>(
      0,
      (sum, plan) => sum + plan.registeredCount,
    );
    final suggested = app.todayPlans.fold<int>(
      0,
      (sum, plan) => sum + app.estimateFor(plan).suggestedServings,
    );

    return Row(
      children: [
        Expanded(
          child: _SummaryTile(
            icon: Icons.groups_2_outlined,
            value: '$registered',
            label: 'Registered',
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryTile(
            icon: Icons.restaurant_outlined,
            value: '$suggested',
            label: 'Suggested',
            highlighted: true,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SummaryTile(
            icon: Icons.event_note_outlined,
            value: '${app.todayPlans.length}',
            label: 'Meals today',
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.icon,
    required this.value,
    required this.label,
    this.highlighted = false,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final background = highlighted
        ? scheme.primaryContainer.withValues(alpha: 0.55)
        : scheme.surface;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 10, 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: highlighted
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
