import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;

    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'communitylink.db');
    final opened = await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        final batch = db.batch();
        batch.execute('''
          CREATE TABLE meal_plans (
            id TEXT PRIMARY KEY,
            date TEXT NOT NULL,
            meal_type TEXT NOT NULL,
            menu_name TEXT NOT NULL DEFAULT '',
            notes TEXT NOT NULL DEFAULT '',
            actual_count INTEGER,
            registered_snapshot INTEGER,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
        batch.execute(
          'CREATE INDEX idx_meal_plans_date ON meal_plans(date)',
        );
        batch.execute(
          'CREATE INDEX idx_meal_plans_type ON meal_plans(meal_type)',
        );
        batch.execute('''
          CREATE TABLE registrations (
            id TEXT PRIMARY KEY,
            meal_plan_id TEXT NOT NULL,
            name TEXT NOT NULL DEFAULT '',
            headcount INTEGER NOT NULL,
            note TEXT NOT NULL DEFAULT '',
            created_at INTEGER NOT NULL,
            FOREIGN KEY (meal_plan_id) REFERENCES meal_plans(id)
              ON DELETE CASCADE
          )
        ''');
        batch.execute(
          'CREATE INDEX idx_registrations_plan ON registrations(meal_plan_id)',
        );
        batch.execute('''
          CREATE TABLE ingredients (
            id TEXT PRIMARY KEY,
            meal_plan_id TEXT NOT NULL,
            name TEXT NOT NULL,
            qty_per_serving REAL NOT NULL,
            unit TEXT NOT NULL DEFAULT '',
            checked INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL,
            FOREIGN KEY (meal_plan_id) REFERENCES meal_plans(id)
              ON DELETE CASCADE
          )
        ''');
        batch.execute(
          'CREATE INDEX idx_ingredients_plan ON ingredients(meal_plan_id)',
        );
        batch.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
        await batch.commit(noResult: true);
      },
    );

    _database = opened;
    return opened;
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    await db?.close();
  }
}
