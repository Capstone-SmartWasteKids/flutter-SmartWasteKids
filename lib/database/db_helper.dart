import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  DBHelper._privateConstructor();
  static final DBHelper instance = DBHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('smartwastekids.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    // Table Users
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT UNIQUE,
        password TEXT,
        profile_photo TEXT
      )
    ''');

    // Table Achievement Points
    await db.execute('''
      CREATE TABLE achievements(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        type TEXT,
        points INTEGER,
        date TEXT,
        FOREIGN KEY(user_id) REFERENCES users(id)
      )
    ''');

    // Table Detected Trash
    await db.execute('''
      CREATE TABLE detected_trash(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        image_path TEXT,
        type_sampah TEXT,
        organic INTEGER,
        can_recycle INTEGER,
        recycle_example TEXT,
        detected_time TEXT,
        FOREIGN KEY(user_id) REFERENCES users(id)
      )
    ''');
  }

  // Fungsi Helper untuk insert, query, update
  Future<int> insert(String table, Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert(table, row);
  }

  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    final db = await instance.database;
    return await db.query(table);
  }

  Future<int> update(String table, Map<String, dynamic> row, String where, List<dynamic> args) async {
    final db = await instance.database;
    return await db.update(table, row, where: where, whereArgs: args);
  }

  Future<int> delete(String table, String where, List<dynamic> args) async {
    final db = await instance.database;
    return await db.delete(table, where: where, whereArgs: args);
  }
}
