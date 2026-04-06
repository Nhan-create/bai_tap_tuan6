import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/sinhvien.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) return _database!;
    _database = await _initDB('sinhvien.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS sinhvien (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  email TEXT NOT NULL
)
''');
  }

  Future<int> insertSinhVien(SinhVien sv) async {
    final db = await instance.database;
    return await db.insert('sinhvien', sv.toMap());
  }

  Future<List<SinhVien>> getSinhViens() async {
    final db = await instance.database;
    final result = await db.query('sinhvien');
    return result.map((json) => SinhVien.fromMap(json)).toList();
  }

  Future<int> updateSinhVien(SinhVien sv) async {
    final db = await instance.database;
    return await db.update(
      'sinhvien',
      sv.toMap(),
      where: 'id = ?',
      whereArgs: [sv.id],
    );
  }

  Future<int> deleteSinhVien(int id) async {
    final db = await instance.database;
    return await db.delete(
      'sinhvien',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}