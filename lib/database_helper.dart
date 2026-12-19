import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? database;

  // Open or create the database
  Future<Database> initDatabase() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, 'goals.db');

    database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE goals (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            subject TEXT,
            hours INTEGER,
            done INTEGER
          )
        ''');
      },
    );

    return database!;
  }

  // Get the database
  Future<Database> getDatabase() async {
    if (database == null) {
      return await initDatabase();
    }

    return database!;
  }

  // Add a new goal
  Future<int> insertGoal(Map<String, dynamic> goal) async {
    final db = await getDatabase();

    int id = await db.insert('goals', {
      'subject': goal['subject'],
      'hours': goal['hours'],
      'done': goal['done'] == true ? 1 : 0,
    });

    return id;
  }

  // Read all goals
  Future<List<Map<String, dynamic>>> getGoals() async {
    final db = await getDatabase();

    List<Map<String, dynamic>> goals = await db.query('goals');

    return goals.map((goal) {
      return {
        'id': goal['id'],
        'subject': goal['subject'],
        'hours': goal['hours'],
        'done': goal['done'] == 1,
      };
    }).toList();
  }

  // Change goal status
  Future<int> updateGoal(int id, bool done) async {
    final db = await getDatabase();

    return await db.update(
      'goals',
      {'done': done ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Remove a goal
  Future<int> deleteGoal(int id) async {
    final db = await getDatabase();

    return await db.delete(
      'goals',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}