import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import '../model/user.dart';
import '../model/sinhvien.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'bai5.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE sinhviens(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hoTen TEXT NOT NULL,
        mssv TEXT NOT NULL,
        diemTB REAL NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          email TEXT UNIQUE NOT NULL,
          password TEXT NOT NULL
        )
      ''');
    }
  }

  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap(), conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  Future<User?> loginUser(String email, String passwordHash) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, passwordHash],
    );
    if (maps.isEmpty) return null;
    return User.fromMap(maps.first);
  }

  Future<int> insertSinhVien(SinhVien sv) async {
    final db = await database;
    return await db.insert('sinhviens', sv.toMap());
  }

  Future<List<SinhVien>> getAllSinhVien() async {
    final db = await database;
    final maps = await db.query('sinhviens');
    return maps.map((m) => SinhVien.fromMap(m)).toList();
  }

  Future<int> updateSinhVien(SinhVien sv) async {
    final db = await database;
    return await db.update('sinhviens', sv.toMap(), where: 'id = ?', whereArgs: [sv.id]);
  }

  Future<int> deleteSinhVien(int id) async {
    final db = await database;
    return await db.delete('sinhviens', where: 'id = ?', whereArgs: [id]);
  }
}