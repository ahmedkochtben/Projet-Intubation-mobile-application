import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user.dart';
import '../models/patient.dart';
import '../models/intubation.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('intub_app.db');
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

  Future<void> _createDB(Database db, int version) async {
    // Table Users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        name TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // Table Patients
    await db.execute('''
      CREATE TABLE patients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        telephone TEXT,
        sexe TEXT NOT NULL,
        dateNaissance TEXT NOT NULL,
        bmi REAL,
        userId TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Table Intubations
    await db.execute('''
      CREATE TABLE intubations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patientId INTEGER NOT NULL,
        date TEXT NOT NULL,
        intubationDifficileAtcd INTEGER DEFAULT 0,
        saos INTEGER DEFAULT 0,
        diabete INTEGER DEFAULT 0,
        goitre INTEGER DEFAULT 0,
        maladieRhumatismale INTEGER DEFAULT 0,
        traumatismeCervical INTEGER DEFAULT 0,
        brulureCervicoFaciale INTEGER DEFAULT 0,
        brulureLocalisation TEXT,
        dysmorphieFaciale INTEGER DEFAULT 0,
        dysmorphieLocalisation TEXT,
        tumeurCervicoFaciale INTEGER DEFAULT 0,
        tumeurLocalisation TEXT,
        ronflement INTEGER DEFAULT 0,
        dysphonie INTEGER DEFAULT 0,
        dysphagie INTEGER DEFAULT 0,
        acteOperatoire TEXT,
        scoreASA TEXT DEFAULT 'I',
        mallampati TEXT DEFAULT 'I',
        distanceThyromentonniere TEXT DEFAULT '>6cm',
        ouvertureBuccale TEXT DEFAULT '>35mm',
        tourDeCou TEXT DEFAULT '<45cm',
        mobiliteCervicale TEXT DEFAULT 'Souple',
        macroglossie INTEGER DEFAULT 0,
        scoreStopBang INTEGER,
        intubationPrevue TEXT DEFAULT 'Facile',
        typeIntubation TEXT DEFAULT 'Orale',
        nombreTentatives INTEGER DEFAULT 1,
        videoLaryngoscope INTEGER DEFAULT 0,
        guideEichmann INTEGER DEFAULT 0,
        scoreCormack TEXT DEFAULT 'I',
        intubationDifficileSfar INTEGER DEFAULT 0,
        complications TEXT,
        photos TEXT,
        audioPath TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        FOREIGN KEY (patientId) REFERENCES patients (id) ON DELETE CASCADE
      )
    ''');
  }

  // ============ USER OPERATIONS ============
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap()..remove('id'));
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<User?> authenticateUser(String email, String password) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  // ============ PATIENT OPERATIONS ============
  Future<int> insertPatient(Patient patient) async {
    final db = await database;
    return await db.insert('patients', patient.toMap()..remove('id'));
  }

  Future<List<Patient>> getPatients({String? userId}) async {
    final db = await database;
    List<Map<String, dynamic>> maps;
    if (userId != null) {
      maps = await db.query(
        'patients',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'updatedAt DESC',
      );
    } else {
      maps = await db.query('patients', orderBy: 'updatedAt DESC');
    }
    return maps.map((map) => Patient.fromMap(map)).toList();
  }

  Future<Patient?> getPatient(int id) async {
    final db = await database;
    final maps = await db.query(
      'patients',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Patient.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updatePatient(Patient patient) async {
    final db = await database;
    return await db.update(
      'patients',
      patient.toMap(),
      where: 'id = ?',
      whereArgs: [patient.id],
    );
  }

  Future<int> deletePatient(int id) async {
    final db = await database;
    return await db.delete(
      'patients',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Patient>> searchPatients(String query) async {
    final db = await database;
    final maps = await db.query(
      'patients',
      where: 'nom LIKE ? OR prenom LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'updatedAt DESC',
    );
    return maps.map((map) => Patient.fromMap(map)).toList();
  }

  // ============ INTUBATION OPERATIONS ============
  Future<int> insertIntubation(Intubation intubation) async {
    final db = await database;
    return await db.insert('intubations', intubation.toMap()..remove('id'));
  }

  Future<List<Intubation>> getIntubations(int patientId) async {
    final db = await database;
    final maps = await db.query(
      'intubations',
      where: 'patientId = ?',
      whereArgs: [patientId],
      orderBy: 'date DESC',
    );
    return maps.map((map) => Intubation.fromMap(map)).toList();
  }

  Future<Intubation?> getIntubation(int id) async {
    final db = await database;
    final maps = await db.query(
      'intubations',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Intubation.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateIntubation(Intubation intubation) async {
    final db = await database;
    return await db.update(
      'intubations',
      intubation.toMap(),
      where: 'id = ?',
      whereArgs: [intubation.id],
    );
  }

  Future<int> deleteIntubation(int id) async {
    final db = await database;
    return await db.delete(
      'intubations',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getIntubationCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM intubations');
    return result.first['count'] as int;
  }

  Future<int> getPatientCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM patients');
    return result.first['count'] as int;
  }

  Future<List<Intubation>> getAllIntubations() async {
    final db = await database;
    final maps = await db.query('intubations', orderBy: 'date DESC');
    return maps.map((map) => Intubation.fromMap(map)).toList();
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
