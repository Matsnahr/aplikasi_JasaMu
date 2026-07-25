import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static final DbHelper _instance = DbHelper._internal();
  factory DbHelper() => _instance;
  DbHelper._internal();

  static Database? _database;
  
  // --- MOCK DATABASE KHUSUS UNTUK TESTING DI CHROME (WEB) ---
  // Karena sqflite standar tidak mendukung Web, kita gunakan penyimpanan memori sementara
  // agar form login/register tetap bisa dites di Chrome tanpa error.
  static final List<Map<String, dynamic>> _webMockDb = [];
  static int _webIdCounter = 1;

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('sqflite tidak mendukung web secara langsung. Gunakan mock database.');
    }
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'jasamu.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT,
        password TEXT,
        phone TEXT,
        gender TEXT,
        role TEXT,
        address TEXT
      )
    ''');
  }

  Future<int> registerUser(Map<String, dynamic> user) async {
    if (kIsWeb) {
      // Logika Mock untuk Chrome (Web)
      final newUser = Map<String, dynamic>.from(user);
      newUser['id'] = _webIdCounter++;
      _webMockDb.add(newUser);
      return newUser['id'];
    } else {
      // Logika Asli untuk Android/iOS
      Database db = await database;
      return await db.insert('users', user);
    }
  }

  Future<Map<String, dynamic>?> loginUser(String phone, String password) async {
    if (kIsWeb) {
      // Logika Mock untuk Chrome (Web)
      try {
        return _webMockDb.firstWhere((u) => u['phone'] == phone && u['password'] == password);
      } catch (e) {
        return null;
      }
    } else {
      // Logika Asli untuk Android/iOS
      Database db = await database;
      List<Map<String, dynamic>> results = await db.query(
        'users',
        where: 'phone = ? AND password = ?',
        whereArgs: [phone, password],
      );

      if (results.isNotEmpty) {
        return results.first;
      }
      return null;
    }
  }

  Future<Map<String, dynamic>?> getUserByPhone(String phone) async {
    if (kIsWeb) {
      // Logika Mock untuk Chrome (Web)
      try {
        return _webMockDb.firstWhere((u) => u['phone'] == phone);
      } catch (e) {
        return null;
      }
    } else {
      // Logika Asli untuk Android/iOS
      Database db = await database;
      List<Map<String, dynamic>> results = await db.query(
        'users',
        where: 'phone = ?',
        whereArgs: [phone],
      );

      if (results.isNotEmpty) {
        return results.first;
      }
      return null;
    }
  }
}
