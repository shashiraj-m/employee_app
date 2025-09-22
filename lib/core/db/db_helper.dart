import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../data/models/local_user_model.dart';

class DBHelper {
  static Database? _db;
  static const String _tableName = "local_user";

  Future<Database> get database async {
    if (_db != null) return _db!;

    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'app_database.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY,
            name TEXT,
            email TEXT,
            photo TEXT
          )
        ''');
      },
    );
  }

  Future<void> insertUser(LocalUserModel user) async {
    final db = await database;
    await db.insert(
      _tableName,
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }


  Future<LocalUserModel?> getUser() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(_tableName);

    if (result.isNotEmpty) {
      return LocalUserModel.fromMap(result.first);
    }
    return null;
  }


  Future<void> deleteUser() async {
    final db = await database;
    await db.delete(_tableName);
  }
}
