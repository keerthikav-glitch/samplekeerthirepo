import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../core/dates.dart';
import 'app_database.dart';
import 'models/models.dart';

class MealRepository {
  MealRepository({Future<Database> Function()? databaseProvider})
    : _databaseProvider =
          databaseProvider ?? (() => AppDatabase.instance.database);

  final Future<Database> Function() _databaseProvider;

  Future<Database> get _db => _databaseProvider();

  Future<List<MealPlan>> getMealPlans() async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT p.*, IFNULL(SUM(r.headcount), 0) AS registered_count
      FROM meal_plans p
      LEFT JOIN registrations r ON r.meal_plan_id = p.id
      GROUP BY p.id
      ORDER BY p.date DESC, p.meal_type ASC
    ''');
    return rows.map(MealPlan.fromMap).toList();
  }

  Future<MealPlan?> getMealPlan(String id) async {
    final db = await _db;
    final rows = await db.rawQuery('''
      SELECT p.*,
        (SELECT IFNULL(SUM(r.headcount), 0)
         FROM registrations r
         WHERE r.meal_plan_id = p.id) AS registered_count
      FROM meal_plans p
      WHERE p.id = ?
      LIMIT 1
    ''', [id]);
    if (rows.isEmpty) return null;
    return MealPlan.fromMap(rows.first);
  }

  Future<void> saveMealPlan(MealPlan plan, {required bool isNew}) async {
    final db = await _db;
    if (isNew) {
      await db.insert('meal_plans', plan.toMap());
    } else {
      await db.update(
        'meal_plans',
        plan.toMap(),
        where: 'id = ?',
        whereArgs: [plan.id],
      );
    }
  }

  Future<void> deleteMealPlan(String id) async {
    final db = await _db;
    await db.delete('meal_plans', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Registration>> getRegistrations(String mealPlanId) async {
    final db = await _db;
    final rows = await db.query(
      'registrations',
      where: 'meal_plan_id = ?',
      whereArgs: [mealPlanId],
      orderBy: 'created_at ASC',
    );
    return rows.map(Registration.fromMap).toList();
  }

  Future<void> insertRegistration(Registration registration) async {
    final db = await _db;
    await db.insert('registrations', registration.toMap());
  }

  Future<void> updateRegistration(Registration registration) async {
    final db = await _db;
    await db.update(
      'registrations',
      registration.toMap(),
      where: 'id = ?',
      whereArgs: [registration.id],
    );
  }

  Future<void> deleteRegistration(String id) async {
    final db = await _db;
    await db.delete('registrations', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Ingredient>> getIngredients(String mealPlanId) async {
    final db = await _db;
    final rows = await db.query(
      'ingredients',
      where: 'meal_plan_id = ?',
      whereArgs: [mealPlanId],
      orderBy: 'created_at ASC',
    );
    return rows.map(Ingredient.fromMap).toList();
  }

  Future<void> insertIngredient(Ingredient ingredient) async {
    final db = await _db;
    await db.insert('ingredients', ingredient.toMap());
  }

  Future<void> updateIngredient(Ingredient ingredient) async {
    final db = await _db;
    await db.update(
      'ingredients',
      ingredient.toMap(),
      where: 'id = ?',
      whereArgs: [ingredient.id],
    );
  }

  Future<void> deleteIngredient(String id) async {
    final db = await _db;
    await db.delete('ingredients', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<AttendanceSample>> getAttendanceSamples(
    MealType mealType, {
    DateTime? before,
    int limit = 8,
  }) async {
    final db = await _db;
    final args = <Object?>[mealType.dbValue];
    var where =
        'meal_type = ? AND actual_count IS NOT NULL '
        'AND registered_snapshot IS NOT NULL';
    if (before != null) {
      where += ' AND date < ?';
      args.add(dateKey(before));
    }
    args.add(limit);

    final rows = await db.rawQuery(
      '''
      SELECT actual_count, registered_snapshot
      FROM meal_plans
      WHERE $where
      ORDER BY date DESC
      LIMIT ?
      ''',
      args,
    );
    return rows
        .map(
          (row) => AttendanceSample(
            actualCount: (row['actual_count'] as num?)?.toInt() ?? 0,
            registeredSnapshot:
                (row['registered_snapshot'] as num?)?.toInt() ?? 0,
          ),
        )
        .toList();
  }

  Future<void> recordActual({
    required String mealPlanId,
    required int actualCount,
  }) async {
    final db = await _db;
    await db.transaction((txn) async {
      final totals = await txn.rawQuery(
        '''
        SELECT IFNULL(SUM(headcount), 0) AS total
        FROM registrations
        WHERE meal_plan_id = ?
        ''',
        [mealPlanId],
      );
      final snapshot = (totals.first['total'] as num?)?.toInt() ?? 0;
      await txn.update(
        'meal_plans',
        {
          'actual_count': actualCount,
          'registered_snapshot': snapshot,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        },
        where: 'id = ?',
        whereArgs: [mealPlanId],
      );
    });
  }

  Future<String?> getSetting(String key) async {
    final db = await _db;
    final rows = await db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await _db;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<bool> seedDemoData() async {
    final db = await _db;
    final count =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM meal_plans'),
        ) ??
        0;
    if (count > 0) return false;

    const uuid = Uuid();
    final now = DateTime.now();
    final today = dateOnly(now);

    final lunch = MealPlan(
      id: uuid.v4(),
      date: today,
      mealType: MealType.lunch,
      menuName: 'Rice, sambar & vegetable poriyal',
      notes: 'Community lunch. Includes a small walk-in buffer.',
      createdAt: now,
      updatedAt: now,
    );
    final dinner = MealPlan(
      id: uuid.v4(),
      date: today,
      mealType: MealType.dinner,
      menuName: 'Chapati with vegetable kurma',
      notes: 'Evening meal for volunteers and nearby families.',
      createdAt: now,
      updatedAt: now,
    );

    final lunchGuests = <(String, int, String)>[
      ('Block A families', 18, 'Weekly registration'),
      ('Volunteers', 12, ''),
      ('Walk-in list', 8, 'Usually 6-10 people'),
    ];
    final dinnerGuests = <(String, int, String)>[
      ('Evening volunteers', 10, ''),
      ('Block C families', 14, 'Registered by phone'),
    ];

    final pastLunch = <(int, int, int)>[
      (7, 42, 45),
      (14, 38, 40),
      (21, 45, 44),
      (28, 40, 42),
    ];
    final pastDinner = <(int, int, int)>[(3, 26, 28), (10, 31, 30)];

    await db.transaction((txn) async {
      Future<void> insertPlan(MealPlan plan) async {
        await txn.insert('meal_plans', plan.toMap());
      }

      await insertPlan(lunch);
      await insertPlan(dinner);

      for (var i = 0; i < lunchGuests.length; i++) {
        final guest = lunchGuests[i];
        await txn.insert(
          'registrations',
          Registration(
            id: uuid.v4(),
            mealPlanId: lunch.id,
            name: guest.$1,
            headcount: guest.$2,
            note: guest.$3,
            createdAt: now.add(Duration(minutes: i)),
          ).toMap(),
        );
      }
      for (var i = 0; i < dinnerGuests.length; i++) {
        final guest = dinnerGuests[i];
        await txn.insert(
          'registrations',
          Registration(
            id: uuid.v4(),
            mealPlanId: dinner.id,
            name: guest.$1,
            headcount: guest.$2,
            note: guest.$3,
            createdAt: now.add(Duration(minutes: i)),
          ).toMap(),
        );
      }

      final lunchIngredients = <(String, double, String)>[
        ('Rice', 0.15, 'kg'),
        ('Toor dal', 0.05, 'kg'),
        ('Mixed vegetables', 0.12, 'kg'),
        ('Sambar powder', 0.005, 'kg'),
        ('Cooking oil', 0.01, 'L'),
      ];
      final dinnerIngredients = <(String, double, String)>[
        ('Wheat flour', 0.09, 'kg'),
        ('Mixed vegetables', 0.12, 'kg'),
        ('Coconut', 0.02, 'kg'),
        ('Cooking oil', 0.008, 'L'),
      ];

      for (var i = 0; i < lunchIngredients.length; i++) {
        final item = lunchIngredients[i];
        await txn.insert(
          'ingredients',
          Ingredient(
            id: uuid.v4(),
            mealPlanId: lunch.id,
            name: item.$1,
            qtyPerServing: item.$2,
            unit: item.$3,
            checked: i < 2,
            createdAt: now.add(Duration(minutes: i)),
          ).toMap(),
        );
      }
      for (var i = 0; i < dinnerIngredients.length; i++) {
        final item = dinnerIngredients[i];
        await txn.insert(
          'ingredients',
          Ingredient(
            id: uuid.v4(),
            mealPlanId: dinner.id,
            name: item.$1,
            qtyPerServing: item.$2,
            unit: item.$3,
            createdAt: now.add(Duration(minutes: i)),
          ).toMap(),
        );
      }

      Future<void> insertPastMeal({
        required int daysAgo,
        required MealType type,
        required int actual,
        required int snapshot,
        required String menu,
      }) async {
        final date = today.subtract(Duration(days: daysAgo));
        final plan = MealPlan(
          id: uuid.v4(),
          date: date,
          mealType: type,
          menuName: menu,
          notes: 'Sample history',
          actualCount: actual,
          registeredSnapshot: snapshot,
          createdAt: date,
          updatedAt: date,
        );
        await txn.insert('meal_plans', plan.toMap());
        await txn.insert(
          'registrations',
          Registration(
            id: uuid.v4(),
            mealPlanId: plan.id,
            name: 'Community group',
            headcount: snapshot,
            createdAt: date,
          ).toMap(),
        );
      }

      for (final item in pastLunch) {
        await insertPastMeal(
          daysAgo: item.$1,
          type: MealType.lunch,
          actual: item.$2,
          snapshot: item.$3,
          menu: 'Rice, sambar & seasonal vegetables',
        );
      }
      for (final item in pastDinner) {
        await insertPastMeal(
          daysAgo: item.$1,
          type: MealType.dinner,
          actual: item.$2,
          snapshot: item.$3,
          menu: 'Chapati with vegetable kurma',
        );
      }
    });

    return true;
  }

  Future<void> clearAllData() async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete('ingredients');
      await txn.delete('registrations');
      await txn.delete('meal_plans');
    });
  }
}
