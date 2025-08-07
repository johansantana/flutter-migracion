import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/persona.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'migracion.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE personas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT,
        edadEstimada INTEGER,
        nacionalidad TEXT,
        fechaHoraDetencion TEXT NOT NULL,
        latitud REAL,
        longitud REAL,
        descripcion TEXT NOT NULL,
        foto BLOB,
        notaVoz TEXT
      )
    ''');
  }

  Future<int> insertPersona(Persona persona) async {
    final db = await database;
    return await db.insert('personas', persona.toMap());
  }

  Future<List<Persona>> getPersonas() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('personas');
    return List.generate(maps.length, (i) {
      return Persona.fromMap(maps[i]);
    });
  }

  Future<Persona?> getPersona(int id) async {
    final db = await database;
    final maps = await db.query(
      'personas',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Persona.fromMap(maps.first);
    }
    return null;
  }

  Future<int> deletePersona(int id) async {
    final db = await database;
    return await db.delete(
      'personas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAllPersonas() async {
    final db = await database;
    return await db.delete('personas');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}