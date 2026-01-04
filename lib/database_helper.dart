import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:retrograde_cosmic/models.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  /// Initialize database (explicitly for testing or startup)
  Future<Database> initDatabase({bool inMemory = false}) async {
    if (_database != null) {
         // If switching modes (unlikely in prod, possible in tests), usually we'd close but for singleton
         // we just assume consistent usage or rely on previous instance if open.
         // For valid testing of fresh DBs, caller should probably not rely on Singleton state 
         // without some reset mechanism. 
         // But here we'll just return it unless we strictly need to reset.
         // To allow test reset:
         if (inMemory && _database!.path != inMemoryDatabasePath) {
             await _database!.close();
             _database = null;
         } else {
             return _database!;
         }
    }
    
    String path;
    if (inMemory) {
      path = inMemoryDatabasePath;
    } else {
      path = join(await getDatabasesPath(), 'checks_manager.db');
    }

    _database = await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return _database!;
  }
  
  Future<Database> get database async {
     if (_database != null) return _database!;
     return await initDatabase();
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE payees(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE banks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT
      )
    ''');
    
    await db.execute('''
      CREATE TABLE checks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        issuanceDate INTEGER,
        dueDate INTEGER,
        bank TEXT,
        amount REAL,
        payeeId INTEGER,
        status TEXT,
        FOREIGN KEY(payeeId) REFERENCES payees(id)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE banks(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT
        )
      ''');
    }
  }

  // Payees
  Future<int> insertPayee(Payee payee) async {
    final db = await database;
    return await db.insert('payees', payee.toMap());
  }

  Future<List<Payee>> getPayees() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('payees');
    return List.generate(maps.length, (i) => Payee.fromMap(maps[i]));
  }

  Future<int> updatePayee(Payee payee) async {
    final db = await database;
    return await db.update(
      'payees',
      payee.toMap(),
      where: 'id = ?',
      whereArgs: [payee.id],
    );
  }

  Future<int> deletePayee(int id) async {
    final db = await database;
    return await db.delete(
      'payees',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Banks
  Future<int> insertBank(Bank bank) async {
    final db = await database;
    return await db.insert('banks', bank.toMap());
  }

  Future<List<Bank>> getBanks() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('banks');
    return List.generate(maps.length, (i) => Bank.fromMap(maps[i]));
  }

  Future<int> updateBank(Bank bank) async {
    final db = await database;
    return await db.update(
      'banks',
      bank.toMap(),
      where: 'id = ?',
      whereArgs: [bank.id],
    );
  }

  Future<int> deleteBank(int id) async {
    final db = await database;
    return await db.delete(
      'banks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Checks
  Future<int> insertCheck(Check check) async {
    final db = await database;
    return await db.insert('checks', check.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Check>> getChecks({String? filterStatus}) async {
    final db = await database;
    List<Map<String, dynamic>> maps;
    if (filterStatus != null) {
        maps = await db.query('checks', where: 'status = ?', whereArgs: [filterStatus]);
    } else {
        maps = await db.query('checks');
    }
    return List.generate(maps.length, (i) => Check.fromMap(maps[i]));
  }
  
  Future<int> updateCheckStatus(int id, String status) async {
    final db = await database;
    return await db.update(
      'checks', 
      {'status': status}, 
      where: 'id = ?', 
      whereArgs: [id]
    );
  }
  
  // Backup & Restore
  Future<String> getDbPath() async {
    return join(await getDatabasesPath(), 'checks_manager.db');
  }

  Future<void> restoreDatabase(String sourcePath) async {
    final dbPath = await getDbPath();
    
    await close();
    
    // Wait a bit to ensure lock is released? Usually close is enough.
    
    final sourceFile = File(sourcePath);
    await sourceFile.copy(dbPath);
    
    // Re-open to verify
    await initDatabase();
  }
  
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
