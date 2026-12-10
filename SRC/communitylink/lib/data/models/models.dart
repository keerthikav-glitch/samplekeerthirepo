import '../../core/dates.dart';

enum MealType {
  breakfast('breakfast', 'Breakfast'),
  lunch('lunch', 'Lunch'),
  dinner('dinner', 'Dinner');

  const MealType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static MealType fromDb(String value) {
    return MealType.values.firstWhere(
      (type) => type.dbValue == value,
      orElse: () => MealType.lunch,
    );
  }
}

class MealPlan {
  const MealPlan({
    required this.id,
    required this.date,
    required this.mealType,
    required this.menuName,
    required this.createdAt,
    required this.updatedAt,
    this.notes = '',
    this.actualCount,
    this.registeredSnapshot,
    this.registeredCount = 0,
  });

  final String id;
  final DateTime date;
  final MealType mealType;
  final String menuName;
  final String notes;
  final int? actualCount;
  final int? registeredSnapshot;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Aggregated headcount from registrations (populated by queries).
  final int registeredCount;

  bool get hasActual => actualCount != null;

  bool get isPast => dateOnly(date).isBefore(dateOnly(DateTime.now()));

  bool get isToday => isSameDay(date, DateTime.now());

  int get variance => (actualCount ?? 0) - (registeredSnapshot ?? 0);

  double? get turnout {
    final actual = actualCount;
    final snapshot = registeredSnapshot;
    if (actual == null || snapshot == null || snapshot <= 0) return null;
    return actual / snapshot;
  }

  MealPlan copyWith({
    DateTime? date,
    MealType? mealType,
    String? menuName,
    String? notes,
    int? actualCount,
    int? registeredSnapshot,
    DateTime? updatedAt,
    int? registeredCount,
  }) {
    return MealPlan(
      id: id,
      date: date ?? this.date,
      mealType: mealType ?? this.mealType,
      menuName: menuName ?? this.menuName,
      notes: notes ?? this.notes,
      actualCount: actualCount ?? this.actualCount,
      registeredSnapshot: registeredSnapshot ?? this.registeredSnapshot,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      registeredCount: registeredCount ?? this.registeredCount,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'date': dateKey(date),
      'meal_type': mealType.dbValue,
      'menu_name': menuName,
      'notes': notes,
      'actual_count': actualCount,
      'registered_snapshot': registeredSnapshot,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory MealPlan.fromMap(Map<String, Object?> map) {
    return MealPlan(
      id: map['id'] as String,
      date: parseDateKey(map['date'] as String),
      mealType: MealType.fromDb((map['meal_type'] as String?) ?? 'lunch'),
      menuName: (map['menu_name'] as String?) ?? '',
      notes: (map['notes'] as String?) ?? '',
      actualCount: (map['actual_count'] as num?)?.toInt(),
      registeredSnapshot: (map['registered_snapshot'] as num?)?.toInt(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['created_at'] as num?)?.toInt() ?? 0,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        (map['updated_at'] as num?)?.toInt() ?? 0,
      ),
      registeredCount: (map['registered_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class Registration {
  const Registration({
    required this.id,
    required this.mealPlanId,
    required this.headcount,
    required this.createdAt,
    this.name = '',
    this.note = '',
  });

  final String id;
  final String mealPlanId;
  final String name;
  final int headcount;
  final String note;
  final DateTime createdAt;

  String get displayName =>
      name.trim().isEmpty ? 'Unnamed group' : name.trim();

  Registration copyWith({
    String? name,
    int? headcount,
    String? note,
  }) {
    return Registration(
      id: id,
      mealPlanId: mealPlanId,
      name: name ?? this.name,
      headcount: headcount ?? this.headcount,
      note: note ?? this.note,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'meal_plan_id': mealPlanId,
      'name': name,
      'headcount': headcount,
      'note': note,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Registration.fromMap(Map<String, Object?> map) {
    return Registration(
      id: map['id'] as String,
      mealPlanId: map['meal_plan_id'] as String,
      name: (map['name'] as String?) ?? '',
      headcount: (map['headcount'] as num?)?.toInt() ?? 0,
      note: (map['note'] as String?) ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['created_at'] as num?)?.toInt() ?? 0,
      ),
    );
  }
}

class Ingredient {
  const Ingredient({
    required this.id,
    required this.mealPlanId,
    required this.name,
    required this.qtyPerServing,
    required this.unit,
    required this.createdAt,
    this.checked = false,
  });

  final String id;
  final String mealPlanId;
  final String name;
  final double qtyPerServing;
  final String unit;
  final bool checked;
  final DateTime createdAt;

  double totalFor(int servings) => qtyPerServing * servings;

  Ingredient copyWith({
    String? name,
    double? qtyPerServing,
    String? unit,
    bool? checked,
  }) {
    return Ingredient(
      id: id,
      mealPlanId: mealPlanId,
      name: name ?? this.name,
      qtyPerServing: qtyPerServing ?? this.qtyPerServing,
      unit: unit ?? this.unit,
      checked: checked ?? this.checked,
      createdAt: createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'meal_plan_id': mealPlanId,
      'name': name,
      'qty_per_serving': qtyPerServing,
      'unit': unit,
      'checked': checked ? 1 : 0,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory Ingredient.fromMap(Map<String, Object?> map) {
    return Ingredient(
      id: map['id'] as String,
      mealPlanId: map['meal_plan_id'] as String,
      name: (map['name'] as String?) ?? '',
      qtyPerServing: (map['qty_per_serving'] as num?)?.toDouble() ?? 0,
      unit: (map['unit'] as String?) ?? '',
      checked: ((map['checked'] as num?)?.toInt() ?? 0) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['created_at'] as num?)?.toInt() ?? 0,
      ),
    );
  }
}

class AttendanceSample {
  const AttendanceSample({
    required this.actualCount,
    required this.registeredSnapshot,
  });

  final int actualCount;
  final int registeredSnapshot;
}
