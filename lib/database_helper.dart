import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('libros.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('CREATE TABLE libros (id INTEGER PRIMARY KEY AUTOINCREMENT, nombre TEXT)');
      },
    );
  }

  Future<int> insert(String nombre) async {
    final db = await instance.database;
    return await db.insert('libros', {'nombre': nombre});
  }

  Future<List<Map<String, dynamic>>> getAll() async {
    final db = await instance.database;
    return await db.query('libros');
  }

  Future<void> delete(int id) async {
    final db = await instance.database;
    await db.delete('libros', where: 'id = ?', whereArgs: [id]);
  }
}