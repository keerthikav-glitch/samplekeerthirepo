import 'package:material_ui/material_ui.dart';

import '../data/models/models.dart';

IconData mealTypeIcon(MealType type) {
  return switch (type) {
    MealType.breakfast => Icons.free_breakfast_rounded,
    MealType.lunch => Icons.lunch_dining_rounded,
    MealType.dinner => Icons.dinner_dining_rounded,
  };
}

class MealTypeBadge extends StatelessWidget {
  const MealTypeBadge({super.key, required this.type});

  final MealType type;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            mealTypeIcon(type),
            size: 16,
            color: scheme.onSecondaryContainer,
          ),
          const SizedBox(width: 5),
          Text(
            type.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSecondaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
