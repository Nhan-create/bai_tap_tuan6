import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/chi_tieu.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'chi_tieu.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE chi_tieu (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            noiDung TEXT NOT NULL,
            soTien REAL NOT NULL,
            ghiChu TEXT
          )
        ''');
      },
    );
  }

  Future<int> insert(ChiTieu chiTieu) async {
    final db = await database;
    return db.insert('chi_tieu', chiTieu.toMap());
  }

  Future<List<ChiTieu>> getAll() async {
    final db = await database;
    final maps = await db.query('chi_tieu', orderBy: 'id DESC');
    return maps.map((map) => ChiTieu.fromMap(map)).toList();
  }

  Future<int> delete(int id) async {
    final db = await database;
    return db.delete('chi_tieu', where: 'id = ?', whereArgs: [id]);
  }
}