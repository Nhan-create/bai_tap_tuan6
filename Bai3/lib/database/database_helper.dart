import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/san_pham.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = join(await getDatabasesPath(), 'sanpham.db');
    return openDatabase(
      dbPath,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE sanphams (
        ma TEXT PRIMARY KEY,
        ten TEXT NOT NULL,
        gia REAL NOT NULL,
        giamGia REAL NOT NULL
      )
    ''');
  }

  Future<int> insert(SanPham sanPham) async {
    final db = await database;
    return db.insert('sanphams', sanPham.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<SanPham>> query() async {
    final db = await database;
    final maps = await db.query('sanphams');
    return maps.map((m) => SanPham.fromMap(m)).toList();
  }

  Future<int> update(SanPham sanPham) async {
    final db = await database;
    return db.update(
      'sanphams',
      sanPham.toMap(),
      where: 'ma = ?',
      whereArgs: [sanPham.ma],
    );
  }

  Future<int> delete(String ma) async {
    final db = await database;
    return db.delete('sanphams', where: 'ma = ?', whereArgs: [ma]);
  }
}