import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/meal_visuals.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/models.dart';
import '../../state/app_state.dart';
import '../plans/meal_plan_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  MealType? _typeFilter;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final completed = app.completedPlans;
    final filtered = _typeFilter == null
        ? completed
        : completed.where((plan) => plan.mealType == _typeFilter).toList();
    final averageAttendance = completed.isEmpty
        ? 0
        : (completed.fold<int>(
                    0,
                    (sum, plan) => sum + (plan.actualCount ?? 0),
                  ) /
                  completed.length)
              .round();
    final turnout = app.averageTurnout;

    return Scaffold(
      appBar: AppBar(
        title: const Text('History & insights'),
      ),
      body: RefreshIndicator(
        onRefresh: app.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
          children: [
            if (completed.isEmpty)
              EmptyState(
                icon: Icons.insights_outlined,
                title: 'No attendance history yet',
                message:
                    'Open a past meal plan and record how many meals were '
                    'served. That history powers future estimates.',
              )
            else ...[
              _StatsCard(
                totalServed: app.totalMealsServed,
                averageAttendance: averageAttendance,
                turnout: turnout,
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All meals'),
                    selected: _typeFilter == null,
                    onSelected: (_) => setState(() => _typeFilter = null),
                  ),
                  for (final type in MealType.values)
                    ChoiceChip(
                      avatar: Icon(mealTypeIcon(type), size: 17),
                      label: Text(type.label),
                      selected: _typeFilter == type,
                      onSelected: (_) => setState(() => _typeFilter = type),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              if (filtered.isEmpty)
                const EmptyState(
                  compact: true,
                  icon: Icons.filter_alt_off_outlined,
                  title: 'No completed meals in this filter',
                  message: 'Try another meal type.',
                )
              else
                for (final plan in filtered)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _HistoryCard(
                      plan: plan,
                      onTap: () => Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) =>
                              MealPlanDetailScreen(planId: plan.id),
                        ),
                      ),
                    ),
                  ),
            ],
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Only meals with a recorded actual count are shown.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({
    required this.totalServed,
    required this.averageAttendance,
    required this.turnout,
  });

  final int totalServed;
  final int averageAttendance;
  final double? turnout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scheme.primaryContainer.withValues(alpha: 0.85),
              scheme.primaryContainer.withValues(alpha: 0.35),
            ],
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
        child: Row(
          children: [
            Expanded(
              child: _Stat(
                value: '$totalServed',
                label: 'Meals served',
              ),
            ),
            _Divider(color: scheme.onPrimaryContainer),
            Expanded(
              child: _Stat(
                value: '$averageAttendance',
                label: 'Avg attendance',
              ),
            ),
            _Divider(color: scheme.onPrimaryContainer),
            Expanded(
              child: _Stat(
                value: turnout == null
                    ? '—'
                    : '${(turnout! * 100).round()}%',
                label: 'Turnout',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 42,
      color: color.withValues(alpha: 0.2),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onPrimaryContainer;

    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color.withValues(alpha: 0.85),
          ),
        ),
      ],
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.plan, required this.onTap});

  final MealPlan plan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final turnout = plan.turnout;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  MealTypeBadge(type: plan.mealType),
                  const Spacer(),
                  Text(
                    prettyDate(plan.date),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                plan.menuName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _HistoryMetric(
                    icon: Icons.restaurant_outlined,
                    label: 'Served ${plan.actualCount}',
                  ),
                  _HistoryMetric(
                    icon: Icons.groups_2_outlined,
                    label: 'Registered ${plan.registeredSnapshot ?? 0}',
                  ),
                  if (turnout != null)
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
                        '${(turnout * 100).round()}% turnout',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onTertiaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryMetric extends StatelessWidget {
  const _HistoryMetric({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 5),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
