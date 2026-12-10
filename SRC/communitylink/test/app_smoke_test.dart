import 'package:communitylink/app.dart';
import 'package:communitylink/core/dates.dart';
import 'package:communitylink/data/meal_repository.dart';
import 'package:communitylink/data/models/models.dart';
import 'package:communitylink/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeMealRepository extends MealRepository {
  FakeMealRepository()
    : super(
        databaseProvider: () async =>
            throw UnimplementedError('Fake repository does not use SQLite'),
      );

  final List<MealPlan> plans = [];
  final Map<String, List<Registration>> registrations = {};
  final Map<String, List<Ingredient>> ingredients = {};
  final Map<MealType, List<AttendanceSample>> samples = {};

  MealPlan _withCount(MealPlan plan) {
    final count = (registrations[plan.id] ?? const [])
        .fold<int>(0, (sum, item) => sum + item.headcount);
    return plan.copyWith(registeredCount: count);
  }

  @override
  Future<List<MealPlan>> getMealPlans() async {
    return plans.map(_withCount).toList();
  }

  @override
  Future<MealPlan?> getMealPlan(String id) async {
    for (final plan in plans) {
      if (plan.id == id) return _withCount(plan);
    }
    return null;
  }

  @override
  Future<List<Registration>> getRegistrations(String mealPlanId) async {
    return List.of(registrations[mealPlanId] ?? const []);
  }

  @override
  Future<List<Ingredient>> getIngredients(String mealPlanId) async {
    return List.of(ingredients[mealPlanId] ?? const []);
  }

  @override
  Future<List<AttendanceSample>> getAttendanceSamples(
    MealType mealType, {
    DateTime? before,
    int limit = 8,
  }) async {
    return List.of(samples[mealType] ?? const []);
  }

  @override
  Future<String?> getSetting(String key) async => '10';

  @override
  Future<void> setSetting(String key, String value) async {}

  @override
  Future<void> insertRegistration(Registration registration) async {
    registrations.putIfAbsent(registration.mealPlanId, () => []).add(
          registration,
        );
  }

  @override
  Future<void> updateRegistration(Registration registration) async {
    final list = registrations[registration.mealPlanId];
    if (list == null) return;
    final index = list.indexWhere((item) => item.id == registration.id);
    if (index >= 0) list[index] = registration;
  }

  @override
  Future<void> deleteRegistration(String id) async {
    for (final list in registrations.values) {
      list.removeWhere((item) => item.id == id);
    }
  }

  @override
  Future<void> insertIngredient(Ingredient ingredient) async {
    ingredients.putIfAbsent(ingredient.mealPlanId, () => []).add(ingredient);
  }

  @override
  Future<void> updateIngredient(Ingredient ingredient) async {
    final list = ingredients[ingredient.mealPlanId];
    if (list == null) return;
    final index = list.indexWhere((item) => item.id == ingredient.id);
    if (index >= 0) list[index] = ingredient;
  }

  @override
  Future<void> deleteIngredient(String id) async {
    for (final list in ingredients.values) {
      list.removeWhere((item) => item.id == id);
    }
  }

  @override
  Future<void> saveMealPlan(MealPlan plan, {required bool isNew}) async {
    final index = plans.indexWhere((item) => item.id == plan.id);
    if (isNew || index < 0) {
      plans.add(plan);
    } else {
      plans[index] = plan;
    }
  }

  @override
  Future<void> deleteMealPlan(String id) async {
    plans.removeWhere((plan) => plan.id == id);
    registrations.remove(id);
    ingredients.remove(id);
  }

  @override
  Future<void> recordActual({
    required String mealPlanId,
    required int actualCount,
  }) async {
    final index = plans.indexWhere((plan) => plan.id == mealPlanId);
    if (index < 0) return;
    final plan = plans[index];
    final snapshot = (registrations[mealPlanId] ?? const []).fold<int>(
      0,
      (sum, item) => sum + item.headcount,
    );
    plans[index] = plan.copyWith(
      actualCount: actualCount,
      registeredSnapshot: snapshot,
    );
  }

  @override
  Future<bool> seedDemoData() async => false;

  @override
  Future<void> clearAllData() async {
    plans.clear();
    registrations.clear();
    ingredients.clear();
  }
}

FakeMealRepository buildFakeRepository() {
  final repository = FakeMealRepository();
  final now = DateTime.now();
  final today = dateOnly(now);
  final lunch = MealPlan(
    id: 'lunch-today',
    date: today,
    mealType: MealType.lunch,
    menuName: 'Rice, sambar & poriyal',
    notes: 'Community lunch',
    createdAt: now,
    updatedAt: now,
  );
  final past = MealPlan(
    id: 'lunch-past',
    date: today.subtract(const Duration(days: 7)),
    mealType: MealType.lunch,
    menuName: 'Rice, sambar & seasonal vegetables',
    notes: 'Sample history',
    actualCount: 42,
    registeredSnapshot: 45,
    createdAt: now,
    updatedAt: now,
  );

  repository.plans.addAll([lunch, past]);
  repository.registrations[lunch.id] = [
    Registration(
      id: 'reg-1',
      mealPlanId: lunch.id,
      name: 'Block A families',
      headcount: 18,
      createdAt: now,
    ),
    Registration(
      id: 'reg-2',
      mealPlanId: lunch.id,
      name: 'Volunteers',
      headcount: 12,
      createdAt: now.add(const Duration(minutes: 1)),
    ),
  ];
  repository.registrations[past.id] = [
    Registration(
      id: 'reg-3',
      mealPlanId: past.id,
      name: 'Community group',
      headcount: 45,
      createdAt: now,
    ),
  ];
  repository.ingredients[lunch.id] = [
    Ingredient(
      id: 'ing-1',
      mealPlanId: lunch.id,
      name: 'Rice',
      qtyPerServing: 0.15,
      unit: 'kg',
      createdAt: now,
    ),
    Ingredient(
      id: 'ing-2',
      mealPlanId: lunch.id,
      name: 'Toor dal',
      qtyPerServing: 0.05,
      unit: 'kg',
      createdAt: now.add(const Duration(minutes: 1)),
    ),
  ];
  repository.samples[MealType.lunch] = const [
    AttendanceSample(actualCount: 42, registeredSnapshot: 45),
    AttendanceSample(actualCount: 38, registeredSnapshot: 40),
  ];
  return repository;
}

Future<AppState> pumpApp(WidgetTester tester) async {
  final state = AppState(repository: buildFakeRepository());
  await state.load();
  await tester.pumpWidget(CommunityLinkApp(state: state));
  await tester.pumpAndSettle();
  return state;
}

Finder navIcon(IconData icon) {
  return find.descendant(
    of: find.byType(NavigationBar),
    matching: find.byIcon(icon),
  );
}

void main() {
  testWidgets('dashboard shows today meal and estimate', (tester) async {
    await pumpApp(tester);

    expect(find.text('CommunityLink'), findsOneWidget);
    expect(find.text('Rice, sambar & poriyal'), findsOneWidget);
    expect(find.text('30 registered'), findsOneWidget);
    expect(find.text('~44 meals'), findsOneWidget);
    expect(find.text('Today\'s meals'), findsOneWidget);
  });

  testWidgets('plans tab opens detail with estimate and ingredients', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(navIcon(Icons.event_note_outlined));
    await tester.pumpAndSettle();
    expect(find.text('All'), findsOneWidget);

    await tester.ensureVisible(find.text('Rice, sambar & poriyal'));
    await tester.tap(find.text('Rice, sambar & poriyal'));
    await tester.pumpAndSettle();

    expect(find.text('Meal details'), findsOneWidget);
    expect(find.text('Suggested quantity'), findsOneWidget);
    expect(find.text('Registrations'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Ingredients'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.textContaining('Rice'), findsWidgets);
  });

  testWidgets('adding a registration updates the headcount', (tester) async {
    await pumpApp(tester);

    await tester.ensureVisible(find.text('Rice, sambar & poriyal'));
    await tester.tap(find.text('Rice, sambar & poriyal'));
    await tester.pumpAndSettle();
    expect(find.text('30 people'), findsAtLeastNWidgets(1));

    await tester.ensureVisible(find.text('Add').first);
    await tester.tap(find.text('Add').first);
    await tester.pumpAndSettle();
    expect(find.text('Add registration'), findsWidgets);

    await tester.enterText(find.byType(TextFormField).at(1), '5');
    final saveButton = find.widgetWithText(
      FilledButton,
      'Add registration',
    );
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('30 people'), findsNothing);
    expect(find.text('35 people'), findsAtLeastNWidgets(1));
  });

  testWidgets('history tab shows attendance insights', (tester) async {
    await pumpApp(tester);

    await tester.tap(navIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Meals served'), findsOneWidget);
    expect(find.text('Turnout'), findsOneWidget);
    expect(find.text('Rice, sambar & seasonal vegetables'), findsOneWidget);
    expect(find.text('42'), findsWidgets);
  });
}
