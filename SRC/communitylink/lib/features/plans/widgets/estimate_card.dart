import 'package:material_ui/material_ui.dart';

import '../../../core/dates.dart';
import '../../estimate/estimate_service.dart';

class EstimateCard extends StatelessWidget {
  const EstimateCard({super.key, required this.estimate});

  final EstimateResult estimate;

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
              scheme.primaryContainer.withValues(alpha: 0.9),
              scheme.primaryContainer.withValues(alpha: 0.4),
            ],
          ),
        ),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.restaurant_menu_rounded,
                  color: scheme.onPrimaryContainer,
                ),
                const SizedBox(width: 8),
                Text(
                  'Suggested quantity',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '${estimate.suggestedServings}',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'meals',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              estimate.hasHistory
                  ? 'From ${estimate.registered} registrations, past '
                        'attendance and a ${formatQuantity(estimate.bufferPercent)}% buffer.'
                  : 'From ${estimate.registered} registrations and a '
                        '${formatQuantity(estimate.bufferPercent)}% buffer. '
                        'Past attendance will improve this.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoPill(
                  icon: Icons.groups_2_outlined,
                  label: 'Registered ${estimate.registered}',
                ),
                _InfoPill(
                  icon: Icons.history_rounded,
                  label: estimate.hasHistory
                      ? 'Avg ${estimate.historicalAverage}'
                      : 'No history yet',
                ),
                _InfoPill(
                  icon: Icons.tune_rounded,
                  label: 'Buffer ${formatQuantity(estimate.bufferPercent)}%',
                ),
              ],
            ),
            const Divider(height: 24),
            Theme(
              data: theme.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 10),
                leading: Icon(
                  Icons.calculate_outlined,
                  color: scheme.onPrimaryContainer,
                ),
                title: Text(
                  'How this is calculated',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                iconColor: scheme.onPrimaryContainer,
                collapsedIconColor: scheme.onPrimaryContainer,
                children: [
                  _CalcRow(
                    label: 'Registered headcount',
                    value: '${estimate.registered} meals',
                  ),
                  _CalcRow(
                    label: 'Past attendance',
                    value: estimate.hasHistory
                        ? 'average of ${estimate.sampleCount} similar meals: '
                              '${estimate.historicalAverage}'
                        : 'none recorded yet',
                  ),
                  _CalcRow(
                    label: 'Baseline',
                    value: 'max(registered, history) = ${estimate.baseline}',
                  ),
                  _CalcRow(
                    label: 'Safety buffer',
                    value:
                        '${estimate.baseline} × '
                        '(100 + ${formatQuantity(estimate.bufferPercent)})/100 '
                        '→ ${estimate.suggestedServings} meals',
                  ),
                  if (estimate.turnoutRate != null)
                    _CalcRow(
                      label: 'Recent turnout',
                      value:
                          '${(estimate.turnoutRate! * 100).round()}% of '
                          'registered people attended',
                      isLast: true,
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

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.onSurfaceVariant),
          const SizedBox(width: 5),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CalcRow extends StatelessWidget {
  const _CalcRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  final String label;
  final String value;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onPrimaryContainer,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
