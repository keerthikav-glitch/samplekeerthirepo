import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/dates.dart';
import '../../core/widgets/section_header.dart';
import '../../state/app_state.dart';
import '../estimate/estimate_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double? _dragValue;
  bool _busy = false;

  Future<void> _setBuffer(AppState app, double value) async {
    await app.setBufferPercent(value);
    if (!mounted) return;
    setState(() => _dragValue = null);
  }

  Future<void> _loadSamples(AppState app) async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Load sample data?'),
        content: const Text(
          'This adds a few past meals and two meals for today so you can try '
          'the app. It only works when there are no meal plans.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Load samples'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final seeded = await app.seedDemoData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            seeded ? 'Sample data loaded.' : 'Sample data needs an empty app.',
          ),
        ),
      );
    } catch (exception) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load sample data: $exception')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clearData(AppState app) async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete all data?'),
        content: const Text(
          'All meal plans, registrations, ingredients and attendance history '
          'will be removed from this device. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete all'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      await app.clearAllData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('All meal data cleared.')),
      );
    } catch (exception) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not clear data: $exception')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final buffer = _dragValue ?? app.bufferPercent;
    final registeredToday = app.todayPlans.fold<int>(
      0,
      (sum, plan) => sum + plan.registeredCount,
    );
    final example = registeredToday == 0
        ? 0
        : EstimateService.calculate(
            registered: registeredToday,
            history: const [],
            bufferPercent: buffer,
          ).suggestedServings;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          const SectionHeader(
            title: 'Estimation',
            subtitle: 'A safety margin for walk-ins and second helpings',
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Safety buffer',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${formatQuantity(buffer)}%',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'The estimate is based on registrations and past '
                    'attendance, then increased by this buffer.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                  Slider(
                    value: buffer,
                    min: 0,
                    max: 50,
                    divisions: 10,
                    label: '${formatQuantity(buffer)}%',
                    onChanged: (value) => setState(() => _dragValue = value),
                    onChangeEnd: (value) => _setBuffer(app, value),
                  ),
                  Text(
                    registeredToday == 0
                        ? 'Add registrations for today to see an example.'
                        : '$registeredToday registered today → $example meals '
                              'suggested.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(
            title: 'Data',
            subtitle: 'Everything stays on this device',
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  enabled: app.plans.isEmpty && !_busy,
                  leading: const Icon(Icons.auto_awesome_outlined),
                  title: const Text('Load sample data'),
                  subtitle: Text(
                    app.plans.isEmpty
                        ? 'Try the app with example meals and history'
                        : 'Available only when there are no meal plans',
                  ),
                  onTap: app.plans.isEmpty && !_busy
                      ? () => _loadSamples(app)
                      : null,
                ),
                const Divider(height: 1),
                ListTile(
                  enabled: !_busy,
                  leading: Icon(
                    Icons.delete_outline_rounded,
                    color: scheme.error,
                  ),
                  title: Text(
                    'Clear all data',
                    style: TextStyle(color: scheme.error),
                  ),
                  subtitle: const Text(
                    'Remove every meal plan, registration and ingredient',
                  ),
                  onTap: _busy ? null : () => _clearData(app),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader(title: 'About'),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.soup_kitchen_rounded,
                          color: scheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'CommunityLink',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            'Version 1.0.0',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Meal registration and quantity estimates for community '
                    'kitchens. Plan a meal, register attendance, and cook with '
                    'confidence.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                  Theme(
                    data: theme.copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: const EdgeInsets.only(bottom: 10),
                      title: Text(
                        'How estimates work',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      children: [
                        Text(
                          '1. Registrations are added up to get the current '
                          'headcount.\n'
                          '2. Recent actual attendance for the same meal type '
                          'is averaged.\n'
                          '3. The larger of the two becomes the baseline.\n'
                          '4. The safety buffer is added and rounded up.\n'
                          '5. Ingredient totals scale with the suggested '
                          'servings.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'No account, no network, no tracking.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
