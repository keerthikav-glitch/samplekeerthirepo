import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../core/dates.dart';
import '../data/meal_repository.dart';
import '../data/models/models.dart';
import '../features/estimate/estimate_service.dart';

class AppState extends ChangeNotifier {
  AppState({MealRepository? repository})
    : _repository = repository ?? MealRepository();

  final MealRepository _repository;

  MealRepository get repository => _repository;

  static const _bufferKey = 'buffer_percent';

  List<MealPlan> plans = const [];
  double bufferPercent = 10;
  bool loading = true;
  String? error;

  Map<MealType, List<AttendanceSample>> _samples = const {};
  bool _loadInFlight = false;

  Future<void> load({bool quiet = false}) async {
    if (_loadInFlight) return;
    _loadInFlight = true;
    if (!quiet) {
      loading = true;
      error = null;
      notifyListeners();
    }

    try {
      final loadedPlans = await _repository.getMealPlans();
      final bufferValue = await _repository.getSetting(_bufferKey);
      final parsedBuffer = double.tryParse(bufferValue ?? '');
      final samples = <MealType, List<AttendanceSample>>{};
      for (final type in MealType.values) {
        samples[type] = await _repository.getAttendanceSamples(type);
      }

      plans = loadedPlans;
      bufferPercent = (parsedBuffer ?? 10).clamp(0, 50).toDouble();
      _samples = samples;
      error = null;
    } catch (exception) {
      error = exception.toString();
    } finally {
      loading = false;
      _loadInFlight = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => load(quiet: true);

  List<MealPlan> get todayPlans {
    final today = dateOnly(DateTime.now());
    final items = plans
        .where((plan) => isSameDay(plan.date, today))
        .toList();
    items.sort((a, b) => a.mealType.index.compareTo(b.mealType.index));
    return items;
  }

  List<MealPlan> get upcomingPlans {
    final today = dateOnly(DateTime.now());
    final limit = today.add(const Duration(days: 8));
    return plans
        .where(
          (plan) =>
              dateOnly(plan.date).isAfter(today) &&
              dateOnly(plan.date).isBefore(limit),
        )
        .toList()
      ..sort((a, b) {
        final byDate = a.date.compareTo(b.date);
        return byDate != 0 ? byDate : a.mealType.index.compareTo(b.mealType.index);
      });
  }

  List<MealPlan> get completedPlans {
    final items = plans.where((plan) => plan.hasActual).toList();
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  int get totalMealsServed => completedPlans.fold<int>(
    0,
    (sum, plan) => sum + (plan.actualCount ?? 0),
  );

  double? get averageTurnout {
    final withSnapshots = completedPlans
        .where((plan) => (plan.registeredSnapshot ?? 0) > 0)
        .toList();
    if (withSnapshots.isEmpty) return null;
    final total = withSnapshots.fold<double>(
      0,
      (sum, plan) => sum + plan.turnout!,
    );
    return total / withSnapshots.length;
  }

  EstimateResult estimateFor(MealPlan plan) {
    return EstimateService.calculate(
      registered: plan.registeredCount,
      history: _samples[plan.mealType] ?? const [],
      bufferPercent: bufferPercent,
    );
  }

  List<AttendanceSample> historyFor(MealType type) =>
      _samples[type] ?? const [];

  Future<void> setBufferPercent(double value) async {
    final safeValue = value.clamp(0, 50).toDouble();
    bufferPercent = safeValue;
    notifyListeners();
    try {
      await _repository.setSetting(_bufferKey, safeValue.toString());
    } catch (exception) {
      error = exception.toString();
      notifyListeners();
    }
  }

  Future<void> savePlan(MealPlan plan, {required bool isNew}) async {
    await _repository.saveMealPlan(plan, isNew: isNew);
    await refresh();
  }

  Future<void> deletePlan(String id) async {
    await _repository.deleteMealPlan(id);
    await refresh();
  }

  Future<void> addRegistration({
    required String planId,
    required String name,
    required int headcount,
    required String note,
  }) async {
    final registration = Registration(
      id: const Uuid().v4(),
      mealPlanId: planId,
      name: name.trim(),
      headcount: headcount,
      note: note.trim(),
      createdAt: DateTime.now(),
    );
    await _repository.insertRegistration(registration);
    await refresh();
  }

  Future<void> updateRegistration(
    Registration existing, {
    required String name,
    required int headcount,
    required String note,
  }) async {
    await _repository.updateRegistration(
      existing.copyWith(
        name: name.trim(),
        headcount: headcount,
        note: note.trim(),
      ),
    );
    await refresh();
  }

  Future<void> deleteRegistration(String id) async {
    await _repository.deleteRegistration(id);
    await refresh();
  }

  Future<void> addIngredient({
    required String planId,
    required String name,
    required double qtyPerServing,
    required String unit,
  }) async {
    final ingredient = Ingredient(
      id: const Uuid().v4(),
      mealPlanId: planId,
      name: name.trim(),
      qtyPerServing: qtyPerServing,
      unit: unit.trim(),
      createdAt: DateTime.now(),
    );
    await _repository.insertIngredient(ingredient);
    await refresh();
  }

  Future<void> updateIngredient(
    Ingredient existing, {
    required String name,
    required double qtyPerServing,
    required String unit,
  }) async {
    await _repository.updateIngredient(
      existing.copyWith(
        name: name.trim(),
        qtyPerServing: qtyPerServing,
        unit: unit.trim(),
      ),
    );
    await refresh();
  }

  Future<void> setIngredientChecked(
    Ingredient ingredient,
    bool checked,
  ) async {
    await _repository.updateIngredient(ingredient.copyWith(checked: checked));
    await refresh();
  }

  Future<void> deleteIngredient(String id) async {
    await _repository.deleteIngredient(id);
    await refresh();
  }

  Future<void> recordActual(String planId, int actualCount) async {
    await _repository.recordActual(
      mealPlanId: planId,
      actualCount: actualCount,
    );
    await refresh();
  }

  Future<bool> seedDemoData() async {
    final seeded = await _repository.seedDemoData();
    if (seeded) await refresh();
    return seeded;
  }

  Future<void> clearAllData() async {
    await _repository.clearAllData();
    await refresh();
  }
}
