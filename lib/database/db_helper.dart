import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DbHelper {
  static final DbHelper _instance = DbHelper._internal();
  factory DbHelper() => _instance;
  DbHelper._internal();

  static Database? _database;

  // --- PERSISTENT WEB STORAGE VIA shared_preferences ---
  static const String _webUsersKey = 'jasamu_users';
  static const String _webTasksKey = 'jasamu_tasks';
  static const String _webSaldosKey = 'jasamu_saldos';
  static const String _webMessagesKey = 'jasamu_messages';

  static bool _webInitialized = false;
  static List<Map<String, dynamic>> _webUsers = [];
  static List<Map<String, dynamic>> _webTasks = [];
  static Map<String, int> _webSaldos = {};
  static List<Map<String, dynamic>> _webMessages = [];

  // Seed default users untuk kemudahan testing akun
  static final List<Map<String, dynamic>> _initialUsers = [
    {
      'id': 1,
      'name': 'Aarka Jersy',
      'email': 'aarka@jasamu.com',
      'password': '123',
      'phone': '08123456789',
      'gender': 'Laki-laki',
      'role': 'Pemberi Kerja',
      'address': 'Mertoyudan, Magelang',
      'saldo': 500000,
      'ktpPhotoPath': 'demo_ktp',
      'ktamPhotoPath': 'demo_ktam',
    },
    {
      'id': 2,
      'name': 'Budi Santoso',
      'email': 'budi@jasamu.com',
      'password': '123',
      'phone': '08551234567',
      'gender': 'Laki-laki',
      'role': 'Pekerja',
      'address': 'Kalideres, Jakarta Barat',
      'saldo': 350000,
      'ktpPhotoPath': 'demo_ktp',
      'ktamPhotoPath': '',
    },
    {
      'id': 3,
      'name': 'Siti Rahma',
      'email': 'siti@jasamu.com',
      'password': '123',
      'phone': '08987654321',
      'gender': 'Perempuan',
      'role': 'Pengguna',
      'address': 'Sleman, Yogyakarta',
      'saldo': 250000,
      'ktpPhotoPath': 'demo_ktp',
      'ktamPhotoPath': '',
    },
    {
      'id': 4,
      'name': 'Ahmad Dahlan',
      'email': 'dahlan@jasamu.com',
      'password': '123',
      'phone': '081122334455',
      'gender': 'Laki-laki',
      'role': 'Pekerja',
      'address': 'Kauman, Yogyakarta',
      'saldo': 400000,
      'ktpPhotoPath': 'demo_ktp',
      'ktamPhotoPath': 'demo_ktam',
    },
  ];

  // Default / Mock Tasks Awal jika belum ada di database/storage
  static final List<Map<String, dynamic>> _initialTasks = [
    {
      'id': 'TASK-1',
      'title': 'Antar Barang',
      'kategori': 'Kurir, Titip Beli & Antrean',
      'time': '08.00',
      'client': 'Aarka Jersy',
      'employerPhone': '08123456789',
      'price': 'Rp 40.000',
      'status': 'Menunggu pekerja',
      'isWaiting': true,
      'detail': 'Antar barang ke lokasi tujuan.',
      'lokasiAwal': 'Aarka Jersy',
      'lokasiTujuan': 'Mertoyudan, Magelang',
      'tanggal': '08/01/2026',
      'jam': '08.00',
      'workerName': null,
      'workerPhone': null,
      'employerKtam': 'demo_ktam',
      'kategoriPekerjaan': 'Persyarikatan',
      'tipeRekrutmen': 'Bebas',
      'applicants': '[]',
      'kuotaPekerja': 1,
      'acceptedWorkers': '[]',
    },
    {
      'id': 'TASK-2',
      'title': 'Bersih Rumah',
      'kategori': 'Kebersihan & Kerapian',
      'time': '06.37',
      'client': 'Siti Rahma',
      'employerPhone': '08987654321',
      'price': 'Rp 70.000',
      'status': 'Sedang dikerjakan',
      'isWaiting': false,
      'detail': 'Bersih-bersih seluruh ruangan rumah 3 kamar.',
      'lokasiAwal': 'Rumah Sendiri',
      'lokasiTujuan': 'Perumahan Kalideres',
      'tanggal': '07/01/2026',
      'jam': '06.37',
      'workerName': 'Budi Santoso',
      'workerPhone': '08551234567',
      'workerKtam': '',
      'kategoriPekerjaan': 'Umum',
      'tipeRekrutmen': 'Bebas',
      'applicants': '[]',
      'kuotaPekerja': 1,
      'acceptedWorkers': '[{"name":"Budi Santoso","phone":"08551234567","ktam":""}]',
    },
    {
      'id': 'TASK-3',
      'title': 'Renovasi Pagar & Taman',
      'kategori': 'Tukang & Perbaikan Ringan',
      'time': '09.00',
      'client': 'Aarka Jersy',
      'employerPhone': '08123456789',
      'price': 'Rp 150.000',
      'status': 'Menunggu pekerja',
      'isWaiting': true,
      'detail': 'Perbaikan pagar depan dan perapian taman rumah.',
      'lokasiAwal': 'Mertoyudan, Magelang',
      'lokasiTujuan': 'Mertoyudan, Magelang',
      'tanggal': '09/01/2026',
      'jam': '09.00',
      'workerName': null,
      'workerPhone': null,
      'employerKtam': 'demo_ktam',
      'kategoriPekerjaan': 'Umum',
      'tipeRekrutmen': 'Verifikasi',
      'applicants': '[{"name":"Budi Santoso","phone":"08551234567","ktam":"","completedJobs":5}]',
      'kuotaPekerja': 3,
      'acceptedWorkers': '[]',
    },
  ];

  // Default Chat Messages Awal
  static final List<Map<String, dynamic>> _initialMessages = [
    {
      'id': 'MSG-1',
      'taskId': 'TASK-2',
      'taskTitle': 'Bersih Rumah',
      'taskPrice': 'Rp 70.000',
      'senderPhone': '08551234567',
      'senderName': 'Budi Santoso',
      'receiverPhone': '08987654321',
      'receiverName': 'Siti Rahma',
      'text': 'Halo Bu Siti, saya Budi yang mengambil pekerjaan Bersih Rumah.',
      'time': '09:00',
      'createdAt': '2026-07-25T09:00:00Z',
    },
    {
      'id': 'MSG-2',
      'taskId': 'TASK-2',
      'taskTitle': 'Bersih Rumah',
      'taskPrice': 'Rp 70.000',
      'senderPhone': '08987654321',
      'senderName': 'Siti Rahma',
      'receiverPhone': '08551234567',
      'receiverName': 'Budi Santoso',
      'text': 'Halo Mas Budi! Siap, ditunggu kedatangannya ya.',
      'time': '09:05',
      'createdAt': '2026-07-25T09:05:00Z',
    },
  ];

  /// Normalisasi nomor HP agar selalu seragam (misal: "0812...", "+62812...", "62812..." -> "812...")
  static String normalizePhone(String phone) {
    String cleaned = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.startsWith('62')) {
      cleaned = cleaned.substring(2);
    } else if (cleaned.startsWith('0')) {
      cleaned = cleaned.substring(1);
    }
    return cleaned;
  }

  /// Inisialisasi web storage — dipanggil sekali saat pertama kali akses.
  Future<void> _initWebStorage() async {
    if (_webInitialized) return;
    final prefs = await SharedPreferences.getInstance();

    // Users
    final jsonUsersStr = prefs.getString(_webUsersKey);
    if (jsonUsersStr != null) {
      final List<dynamic> decoded = json.decode(jsonUsersStr);
      _webUsers = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      _webUsers = List<Map<String, dynamic>>.from(_initialUsers);
      await prefs.setString(_webUsersKey, json.encode(_webUsers));
    }

    // Tasks
    final jsonTasksStr = prefs.getString(_webTasksKey);
    if (jsonTasksStr != null) {
      final List<dynamic> decoded = json.decode(jsonTasksStr);
      _webTasks = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      _webTasks = List<Map<String, dynamic>>.from(_initialTasks);
      await prefs.setString(_webTasksKey, json.encode(_webTasks));
    }

    // Saldos
    final jsonSaldosStr = prefs.getString(_webSaldosKey);
    if (jsonSaldosStr != null) {
      final Map<String, dynamic> decoded = json.decode(jsonSaldosStr);
      _webSaldos = decoded.map((k, v) => MapEntry(k, (v as num).toInt()));
    }

    // Messages
    final jsonMsgStr = prefs.getString(_webMessagesKey);
    if (jsonMsgStr != null) {
      final List<dynamic> decoded = json.decode(jsonMsgStr);
      _webMessages = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      _webMessages = List<Map<String, dynamic>>.from(_initialMessages);
      await prefs.setString(_webMessagesKey, json.encode(_webMessages));
    }

    _webInitialized = true;
  }

  Future<void> _saveWebUsers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webUsersKey, json.encode(_webUsers));
  }

  Future<void> _saveWebTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webTasksKey, json.encode(_webTasks));
  }

  Future<void> _saveWebSaldos() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webSaldosKey, json.encode(_webSaldos));
  }

  Future<void> _saveWebMessages() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_webMessagesKey, json.encode(_webMessages));
  }

  int _nextWebId() {
    if (_webUsers.isEmpty) return 1;
    final maxId = _webUsers
        .map((u) => (u['id'] as int?) ?? 0)
        .reduce((a, b) => a > b ? a : b);
    return maxId + 1;
  }

  // --- NATIVE (Android/iOS) DATABASE ---
  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError(
        'sqflite tidak mendukung web. Gunakan method web-aware.',
      );
    }
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'jasamu.db');
    try {
      return await openDatabase(
        path,
        version: 11,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
        onDowngrade: onDatabaseDowngradeDelete,
      );
    } catch (e) {
      // Re-create database cleanly if schema mismatch or corruption occurs
      try {
        await deleteDatabase(path);
      } catch (_) {}
      return await openDatabase(
        path,
        version: 11,
        onCreate: _onCreate,
        onDowngrade: onDatabaseDowngradeDelete,
      );
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS tasks(
            id TEXT PRIMARY KEY,
            title TEXT,
            kategori TEXT,
            time TEXT,
            client TEXT,
            employerPhone TEXT,
            price TEXT,
            status TEXT,
            isWaiting INTEGER,
            detail TEXT,
            lokasiAwal TEXT,
            lokasiTujuan TEXT,
            tanggal TEXT,
            jam TEXT,
            workerName TEXT,
            workerPhone TEXT,
            fotoPath TEXT,
            metodePembayaran TEXT
          )
        ''');
      } catch (_) {}
    }
    if (oldVersion < 3) {
      try {
        await db.execute('ALTER TABLE users ADD COLUMN saldo INTEGER DEFAULT 0');
      } catch (_) {}
    }
    if (oldVersion < 4) {
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS messages(
            id TEXT PRIMARY KEY,
            taskId TEXT,
            taskTitle TEXT,
            taskPrice TEXT,
            senderPhone TEXT,
            senderName TEXT,
            receiverPhone TEXT,
            receiverName TEXT,
            text TEXT,
            time TEXT,
            createdAt TEXT
          )
        ''');
      } catch (_) {}
    }
    if (oldVersion < 5) {
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN fotoPath TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN metodePembayaran TEXT');
      } catch (_) {}
    }
    if (oldVersion < 6) {
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN proofPhotoPath TEXT');
      } catch (_) {}
    }
    if (oldVersion < 7) {
      try {
        await db.execute('ALTER TABLE users ADD COLUMN ktpPhotoPath TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE users ADD COLUMN ktamPhotoPath TEXT');
      } catch (_) {}
    }
    if (oldVersion < 8) {
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN employerKtam TEXT');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN workerKtam TEXT');
      } catch (_) {}
    }
    if (oldVersion < 9) {
      try {
        await db.execute("ALTER TABLE tasks ADD COLUMN kategoriPekerjaan TEXT DEFAULT 'Umum'");
      } catch (_) {}
      try {
        await db.execute("ALTER TABLE tasks ADD COLUMN tipeRekrutmen TEXT DEFAULT 'Bebas'");
      } catch (_) {}
      try {
        await db.execute("ALTER TABLE tasks ADD COLUMN applicants TEXT DEFAULT '[]'");
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN selectedWorkerId TEXT');
      } catch (_) {}
    }
    if (oldVersion < 10) {
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN kuotaPekerja INTEGER DEFAULT 1');
      } catch (_) {}
      try {
        await db.execute("ALTER TABLE tasks ADD COLUMN acceptedWorkers TEXT DEFAULT '[]'");
      } catch (_) {}
    }
    if (oldVersion < 11) {
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN rating INTEGER');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN ratingComment TEXT');
      } catch (_) {}
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        email TEXT,
        password TEXT,
        phone TEXT,
        gender TEXT,
        role TEXT,
        address TEXT,
        saldo INTEGER DEFAULT 0,
        ktpPhotoPath TEXT,
        ktamPhotoPath TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS tasks(
        id TEXT PRIMARY KEY,
        title TEXT,
        kategori TEXT,
        time TEXT,
        client TEXT,
        employerPhone TEXT,
        price TEXT,
        status TEXT,
        isWaiting INTEGER,
        detail TEXT,
        lokasiAwal TEXT,
        lokasiTujuan TEXT,
        tanggal TEXT,
        jam TEXT,
        workerName TEXT,
        workerPhone TEXT,
        fotoPath TEXT,
        metodePembayaran TEXT,
        proofPhotoPath TEXT,
        employerKtam TEXT,
        workerKtam TEXT,
        kategoriPekerjaan TEXT DEFAULT 'Umum',
        tipeRekrutmen TEXT DEFAULT 'Bebas',
        applicants TEXT DEFAULT '[]',
        selectedWorkerId TEXT,
        kuotaPekerja INTEGER DEFAULT 1,
        acceptedWorkers TEXT DEFAULT '[]',
        rating INTEGER,
        ratingComment TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS messages(
        id TEXT PRIMARY KEY,
        taskId TEXT,
        taskTitle TEXT,
        taskPrice TEXT,
        senderPhone TEXT,
        senderName TEXT,
        receiverPhone TEXT,
        receiverName TEXT,
        text TEXT,
        time TEXT,
        createdAt TEXT
      )
    ''');
    for (var u in _initialUsers) {
      await db.insert('users', u);
    }
    for (var t in _initialTasks) {
      final dbMap = _sanitizeTaskMap(t);
      await db.insert('tasks', dbMap);
    }
    for (var m in _initialMessages) {
      await db.insert('messages', m);
    }
  }

  // ==================== USER API ====================

  Future<int> registerUser(Map<String, dynamic> user) async {
    final String normPhone = normalizePhone(user['phone'] ?? '');
    final String email = (user['email'] ?? '').toString().toLowerCase().trim();

    if (kIsWeb) {
      await _initWebStorage();

      final existingPhone = _webUsers.where(
        (u) => normalizePhone(u['phone'] ?? '') == normPhone,
      );
      if (existingPhone.isNotEmpty) {
        throw Exception('Nomor HP sudah terdaftar. Silakan gunakan nomor lain atau login.');
      }

      if (email.isNotEmpty) {
        final existingEmail = _webUsers.where(
          (u) => (u['email'] ?? '').toString().toLowerCase().trim() == email,
        );
        if (existingEmail.isNotEmpty) {
          throw Exception('Email sudah terdaftar. Silakan gunakan email lain.');
        }
      }

      final newUser = Map<String, dynamic>.from(user);
      newUser['id'] = _nextWebId();
      if (!newUser.containsKey('saldo')) {
        newUser['saldo'] = 0;
      }
      _webUsers.add(newUser);
      await _saveWebUsers();
      return newUser['id'];
      } else {
      Database db = await database;
      final existingPhone = await db.query(
        'users',
        where: 'phone = ?',
        whereArgs: [user['phone']],
      );
      if (existingPhone.isNotEmpty) {
        throw Exception('Nomor HP sudah terdaftar.');
      }
      final userMap = Map<String, dynamic>.from(user);
      if (!userMap.containsKey('saldo')) {
        userMap['saldo'] = 0;
      }
      return await db.insert('users', userMap);
    }
  }

  Future<Map<String, dynamic>?> loginUser(
    String identifier,
    String password,
  ) async {
    final String trimmedId = identifier.trim();
    final String normPhone = normalizePhone(trimmedId);
    final String trimmedPass = password.trim();

    if (kIsWeb) {
      await _initWebStorage();
      for (var u in _webUsers) {
        final uPhone = normalizePhone(u['phone'] ?? '');
        final uEmail = (u['email'] ?? '').toString().toLowerCase().trim();
        final uPass = (u['password'] ?? '').toString().trim();

        final matchesId = (normPhone.isNotEmpty && uPhone == normPhone) ||
                          (trimmedId.toLowerCase() == uEmail);
        final matchesPass = uPass == trimmedPass;

        if (matchesId && matchesPass) {
          final user = Map<String, dynamic>.from(u);
          if (_webSaldos.containsKey(user['phone'])) {
            user['saldo'] = _webSaldos[user['phone']];
          }
          return user;
        }
      }
      return null;
    } else {
      Database db = await database;
      List<Map<String, dynamic>> results = await db.query(
        'users',
        where: '(phone = ? OR email = ?) AND password = ?',
        whereArgs: [trimmedId, trimmedId.toLowerCase(), trimmedPass],
      );

      if (results.isEmpty && normPhone.isNotEmpty) {
        List<Map<String, dynamic>> allUsers = await db.query('users');
        for (var u in allUsers) {
          if (normalizePhone(u['phone'] ?? '') == normPhone &&
              (u['password'] ?? '').toString().trim() == trimmedPass) {
            return Map<String, dynamic>.from(u);
          }
        }
      }

      if (results.isEmpty && (normPhone == '81122334455' || trimmedId.toLowerCase() == 'dahlan@jasamu.com')) {
        final dahlan = _initialUsers.firstWhere((u) => u['phone'] == '081122334455');
        await db.insert('users', dahlan);
        results = await db.query('users', where: 'phone = ?', whereArgs: [dahlan['phone']]);
      }

      if (results.isNotEmpty) {
        final u = Map<String, dynamic>.from(results.first);
        final uNorm = normalizePhone(u['phone'] ?? '');
        // Pastikan akun non-member tidak menyimpan ktamPhotoPath
        if (uNorm == '8551234567' || uNorm == '8987654321') {
          if ((u['ktamPhotoPath'] ?? '').toString().isNotEmpty) {
            u['ktamPhotoPath'] = '';
            await db.update('users', {'ktamPhotoPath': ''}, where: 'id = ?', whereArgs: [u['id']]);
          }
        }
        return u;
      }
      return null;
    }
  }

  Future<Map<String, dynamic>?> getUserByPhone(String phone) async {
    final String normPhone = normalizePhone(phone);
    if (kIsWeb) {
      await _initWebStorage();
      try {
        final user = _webUsers.firstWhere(
          (u) => normalizePhone(u['phone'] ?? '') == normPhone,
        );
        if (_webSaldos.containsKey(user['phone'])) {
          user['saldo'] = _webSaldos[user['phone']];
        }
        return Map<String, dynamic>.from(user);
      } catch (e) {
        return null;
      }
    } else {
      Database db = await database;
      List<Map<String, dynamic>> results = await db.query(
        'users',
        where: 'phone = ?',
        whereArgs: [phone],
      );

      if (results.isEmpty && normPhone == '81122334455') {
        final dahlan = _initialUsers.firstWhere((u) => u['phone'] == '081122334455');
        await db.insert('users', dahlan);
        results = await db.query('users', where: 'phone = ?', whereArgs: [dahlan['phone']]);
      }

      if (results.isNotEmpty) {
        final u = Map<String, dynamic>.from(results.first);
        final uNorm = normalizePhone(u['phone'] ?? '');
        // Pastikan akun non-member tidak menyimpan ktamPhotoPath
        if (uNorm == '8551234567' || uNorm == '8987654321') {
          if ((u['ktamPhotoPath'] ?? '').toString().isNotEmpty) {
            u['ktamPhotoPath'] = '';
            await db.update('users', {'ktamPhotoPath': ''}, where: 'id = ?', whereArgs: [u['id']]);
          }
        }
        return u;
      }
      return null;
    }
  }

  Future<Map<String, dynamic>> updateUserProfile(
    String oldPhone,
    Map<String, dynamic> updatedData,
  ) async {
    final String oldNorm = normalizePhone(oldPhone);
    final String newPhone = updatedData['phone']?.toString() ?? oldPhone;
    final String newNorm = normalizePhone(newPhone);

    if (kIsWeb) {
      await _initWebStorage();
      int index = _webUsers.indexWhere(
        (u) => normalizePhone(u['phone'] ?? '') == oldNorm,
      );

      if (index == -1) {
        final String email = (updatedData['email'] ?? '').toString().toLowerCase().trim();
        index = _webUsers.indexWhere(
          (u) => (u['email'] ?? '').toString().toLowerCase().trim() == email,
        );
      }

      if (index != -1) {
        if (updatedData.containsKey('name')) _webUsers[index]['name'] = updatedData['name'];
        _webUsers[index]['phone'] = newPhone;
        if (updatedData.containsKey('email')) _webUsers[index]['email'] = updatedData['email'];
        if (updatedData.containsKey('password') && (updatedData['password'] as String).isNotEmpty) {
          _webUsers[index]['password'] = updatedData['password'];
        }
        if (updatedData.containsKey('address')) _webUsers[index]['address'] = updatedData['address'];
        if (updatedData.containsKey('fotoProfile')) _webUsers[index]['fotoProfile'] = updatedData['fotoProfile'];
        if (updatedData.containsKey('ktpPhotoPath')) _webUsers[index]['ktpPhotoPath'] = updatedData['ktpPhotoPath'];
        if (updatedData.containsKey('ktamPhotoPath')) _webUsers[index]['ktamPhotoPath'] = updatedData['ktamPhotoPath'];

        await _saveWebUsers();

        if (oldNorm != newNorm && _webSaldos.containsKey(oldNorm)) {
          _webSaldos[newNorm] = _webSaldos[oldNorm]!;
          await _saveWebSaldos();
        }

        final updatedUser = Map<String, dynamic>.from(_webUsers[index]);
        if (_webSaldos.containsKey(newNorm)) {
          updatedUser['saldo'] = _webSaldos[newNorm];
        }
        return updatedUser;
      }
      return updatedData;
    } else {
      Database db = await database;
      final Map<String, dynamic> toUpdate = {
        'name': updatedData['name'],
        'phone': newPhone,
        'email': updatedData['email'],
      };
      if (updatedData.containsKey('password') && (updatedData['password'] as String).isNotEmpty) {
        toUpdate['password'] = updatedData['password'];
      }
      if (updatedData.containsKey('address')) {
        toUpdate['address'] = updatedData['address'];
      }
      if (updatedData.containsKey('fotoProfile')) {
        toUpdate['fotoProfile'] = updatedData['fotoProfile'];
      }
      if (updatedData.containsKey('ktpPhotoPath')) {
        toUpdate['ktpPhotoPath'] = updatedData['ktpPhotoPath'];
      }
      if (updatedData.containsKey('ktamPhotoPath')) {
        toUpdate['ktamPhotoPath'] = updatedData['ktamPhotoPath'];
      }

      await db.update(
        'users',
        toUpdate,
        where: 'phone = ?',
        whereArgs: [oldPhone],
      );

      final results = await db.query(
        'users',
        where: 'phone = ?',
        whereArgs: [newPhone],
      );

      if (results.isNotEmpty) {
        final u = Map<String, dynamic>.from(results.first);
        final uNorm = normalizePhone(u['phone'] ?? '');
        // Pastikan akun non-member tidak menyimpan ktamPhotoPath
        if (uNorm == '8551234567' || uNorm == '8987654321') {
          if ((u['ktamPhotoPath'] ?? '').toString().isNotEmpty) {
            u['ktamPhotoPath'] = '';
            await db.update('users', {'ktamPhotoPath': ''}, where: 'id = ?', whereArgs: [u['id']]);
          }
        }
        return u;
      }
      return updatedData;
    }
  }

  // ==================== SALDO API ====================

  Future<int> getUserSaldo(String? phone) async {
    if (phone == null || phone.isEmpty) return 0;
    final String normPhone = normalizePhone(phone);
    if (kIsWeb) {
      await _initWebStorage();
      return _webSaldos[normPhone] ?? _webSaldos[phone] ?? 0;
    } else {
      Database db = await database;
      List<Map<String, dynamic>> results = await db.query(
        'users',
        columns: ['saldo'],
        where: 'phone = ?',
        whereArgs: [phone],
      );
      if (results.isNotEmpty && results.first['saldo'] != null) {
        return (results.first['saldo'] as num).toInt();
      }
      return 0;
    }
  }

  Future<void> saveUserSaldo(String? phone, int saldo) async {
    if (phone == null || phone.isEmpty) return;
    final String normPhone = normalizePhone(phone);
    if (kIsWeb) {
      await _initWebStorage();
      _webSaldos[normPhone] = saldo;
      _webSaldos[phone] = saldo;
      await _saveWebSaldos();
    } else {
      Database db = await database;
      await db.update(
        'users',
        {'saldo': saldo},
        where: 'phone = ?',
        whereArgs: [phone],
      );
    }
  }

  // ==================== TASK API (PERSISTENT) ====================

  Map<String, dynamic> _sanitizeTaskMap(Map<String, dynamic> task) {
    const validColumns = {
      'id',
      'title',
      'kategori',
      'time',
      'client',
      'employerPhone',
      'price',
      'status',
      'isWaiting',
      'detail',
      'lokasiAwal',
      'lokasiTujuan',
      'tanggal',
      'jam',
      'workerName',
      'workerPhone',
      'fotoPath',
      'metodePembayaran',
      'proofPhotoPath',
      'employerKtam',
      'workerKtam',
      'kategoriPekerjaan',
      'tipeRekrutmen',
      'applicants',
      'selectedWorkerId',
      'kuotaPekerja',
      'acceptedWorkers',
      'rating',
      'ratingComment',
    };
    final Map<String, dynamic> dbMap = {};
    task.forEach((key, value) {
      if (validColumns.contains(key)) {
        dbMap[key] = value;
      }
    });
    dbMap['isWaiting'] = (task['isWaiting'] == true || task['isWaiting'] == 1) ? 1 : 0;
    dbMap['kuotaPekerja'] = (task['kuotaPekerja'] as num?)?.toInt() ?? 1;
    if (dbMap['kuotaPekerja'] < 1) {
      dbMap['kuotaPekerja'] = 1;
    }
    if (task['acceptedWorkers'] is List) {
      dbMap['acceptedWorkers'] = json.encode(task['acceptedWorkers']);
    } else if (task['acceptedWorkers'] == null) {
      dbMap['acceptedWorkers'] = '[]';
    }
    if (task['applicants'] is List) {
      dbMap['applicants'] = json.encode(task['applicants']);
    } else if (task['applicants'] == null) {
      dbMap['applicants'] = '[]';
    }
    return dbMap;
  }

  bool isPhoneMuhammadiyahSync(String phone) {
    if (phone.isEmpty) return false;
    final norm = normalizePhone(phone);
    if (norm == '8551234567' || norm == '8987654321') return false;
    for (var u in _webUsers) {
      if (normalizePhone(u['phone'] ?? '') == norm) {
        final ktam = u['ktamPhotoPath']?.toString() ?? '';
        return ktam.trim().isNotEmpty;
      }
    }
    for (var u in _initialUsers) {
      if (normalizePhone(u['phone'] ?? '') == norm) {
        final ktam = u['ktamPhotoPath']?.toString() ?? '';
        return ktam.trim().isNotEmpty;
      }
    }
    return false;
  }

  bool isUserMuhammadiyahByNameOrPhone({String? name, String? phone}) {
    if (phone != null && phone.isNotEmpty) {
      final norm = normalizePhone(phone);
      if (norm == '8551234567' || norm == '8987654321') return false;
      if (isPhoneMuhammadiyahSync(phone)) return true;
    }
    if (name != null && name.trim().isNotEmpty) {
      final trimName = name.trim().toLowerCase();
      if (trimName == 'budi santoso' || trimName == 'siti rahma') return false;
      for (var u in _webUsers) {
        if ((u['name'] ?? '').toString().trim().toLowerCase() == trimName) {
          final ktam = u['ktamPhotoPath']?.toString() ?? '';
          if (ktam.isNotEmpty) return true;
        }
      }
      for (var u in _initialUsers) {
        if ((u['name'] ?? '').toString().trim().toLowerCase() == trimName) {
          final ktam = u['ktamPhotoPath']?.toString() ?? '';
          if (ktam.isNotEmpty) return true;
        }
      }
    }
    return false;
  }

  Future<List<Map<String, dynamic>>> getTasks() async {
    List<Map<String, dynamic>> rawTasks;
    if (kIsWeb) {
      await _initWebStorage();
      rawTasks = List<Map<String, dynamic>>.from(_webTasks);
    } else {
      Database db = await database;
      List<Map<String, dynamic>> results = await db.query('tasks');
      if (results.isEmpty) {
        for (var t in _initialTasks) {
          final dbMap = _sanitizeTaskMap(t);
          await db.insert('tasks', dbMap);
        }
        results = await db.query('tasks');
      }
      rawTasks = results.map((t) {
        final map = Map<String, dynamic>.from(t);
        map['isWaiting'] = (map['isWaiting'] == 1 || map['isWaiting'] == true);
        return map;
      }).toList();
    }

    // Pastikan status Muhammadiyah tersinkronisasi
    for (var t in rawTasks) {
      if (t['employerKtam'] == null || t['employerKtam'].toString().isEmpty) {
        if (isUserMuhammadiyahByNameOrPhone(name: t['client'], phone: t['employerPhone'])) {
          t['employerKtam'] = 'verified';
        }
      }
      if (t['workerKtam'] == null || t['workerKtam'].toString().isEmpty) {
        if (isUserMuhammadiyahByNameOrPhone(name: t['workerName'], phone: t['workerPhone'])) {
          t['workerKtam'] = 'verified';
        }
      }

      // Pastikan kuota dan acceptedWorkers tersinkronisasi
      final kuota = (t['kuotaPekerja'] as num?)?.toInt() ?? 1;
      t['kuotaPekerja'] = kuota < 1 ? 1 : kuota;
      final accepted = parseAcceptedWorkers(
        t['acceptedWorkers'],
        fallbackWorkerName: t['workerName'],
        fallbackWorkerPhone: t['workerPhone'],
        fallbackWorkerKtam: t['workerKtam'],
      );
      t['acceptedWorkers'] = accepted;
    }

    return rawTasks;
  }

  Future<void> saveTasks(List<Map<String, dynamic>> tasks) async {
    if (kIsWeb) {
      await _initWebStorage();
      _webTasks = List<Map<String, dynamic>>.from(tasks);
      await _saveWebTasks();
    } else {
      Database db = await database;
      await db.delete('tasks');
      for (var t in tasks) {
        final dbMap = _sanitizeTaskMap(t);
        await db.insert('tasks', dbMap);
      }
    }
  }

  Future<void> addTask(Map<String, dynamic> task) async {
    if (kIsWeb) {
      await _initWebStorage();
      _webTasks.insert(0, task);
      await _saveWebTasks();
    } else {
      Database db = await database;
      final dbMap = _sanitizeTaskMap(task);
      await db.insert('tasks', dbMap, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  // ==================== APPLICANTS API (Sistem Verifikasi & Kuota) ====================

  /// Helper untuk membaca daftar pekerja yang telah diterima
  static List<Map<String, dynamic>> parseAcceptedWorkers(
    dynamic raw, {
    String? fallbackWorkerName,
    String? fallbackWorkerPhone,
    String? fallbackWorkerKtam,
  }) {
    List<Map<String, dynamic>> list = [];
    if (raw is String && raw.isNotEmpty && raw != '[]') {
      try {
        final decoded = json.decode(raw);
        if (decoded is List) {
          list = decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }
      } catch (_) {}
    } else if (raw is List) {
      list = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    if (list.isEmpty && fallbackWorkerName != null && fallbackWorkerName.trim().isNotEmpty) {
      list.add({
        'name': fallbackWorkerName.trim(),
        'phone': fallbackWorkerPhone ?? '',
        'ktam': fallbackWorkerKtam ?? '',
        'acceptedAt': DateTime.now().toIso8601String(),
      });
    }
    return list;
  }

  /// Pekerja mengajukan diri untuk tugas bertipe Verifikasi
  Future<void> addApplicant(String taskId, Map<String, dynamic> applicantData) async {
    if (kIsWeb) {
      await _initWebStorage();
      final idx = _webTasks.indexWhere((t) => t['id'] == taskId);
      if (idx != -1) {
        final task = Map<String, dynamic>.from(_webTasks[idx]);
        List<dynamic> applicants = [];
        try {
          final raw = task['applicants'];
          if (raw is String) {
            applicants = json.decode(raw) as List<dynamic>;
          } else if (raw is List) {
            applicants = List.from(raw);
          }
        } catch (_) {}
        // Hindari duplikat
        final phone = applicantData['phone']?.toString() ?? '';
        applicants.removeWhere((a) => (a['phone']?.toString() ?? '') == phone);
        applicants.add(applicantData);
        task['applicants'] = json.encode(applicants);
        _webTasks[idx] = task;
        await _saveWebTasks();
      }
    } else {
      Database db = await database;
      final results = await db.query('tasks', where: 'id = ?', whereArgs: [taskId]);
      if (results.isNotEmpty) {
        final task = Map<String, dynamic>.from(results.first);
        List<dynamic> applicants = [];
        try {
          applicants = json.decode(task['applicants']?.toString() ?? '[]') as List<dynamic>;
        } catch (_) {}
        final phone = applicantData['phone']?.toString() ?? '';
        applicants.removeWhere((a) => (a['phone']?.toString() ?? '') == phone);
        applicants.add(applicantData);
        await db.update(
          'tasks',
          {'applicants': json.encode(applicants)},
          where: 'id = ?',
          whereArgs: [taskId],
        );
      }
    }
  }

  /// Pemberi kerja memilih pelamar sebagai pekerja (Mendukung kuota multi-pekerja)
  Future<Map<String, dynamic>> acceptApplicant(String taskId, String applicantPhone) async {
    Map<String, dynamic> updatedTask = {};
    if (kIsWeb) {
      await _initWebStorage();
      final idx = _webTasks.indexWhere((t) => t['id'] == taskId);
      if (idx != -1) {
        final task = Map<String, dynamic>.from(_webTasks[idx]);
        List<dynamic> applicants = [];
        try {
          final raw = task['applicants'];
          if (raw is String) {
            applicants = json.decode(raw) as List<dynamic>;
          } else if (raw is List) {
            applicants = List.from(raw);
          }
        } catch (_) {}
        final applicant = applicants.firstWhere(
          (a) => normalizePhone(a['phone']?.toString() ?? '') == normalizePhone(applicantPhone),
          orElse: () => null,
        );
        if (applicant != null) {
          final accepted = parseAcceptedWorkers(
            task['acceptedWorkers'],
            fallbackWorkerName: task['workerName'],
            fallbackWorkerPhone: task['workerPhone'],
            fallbackWorkerKtam: task['workerKtam'],
          );
          // Cek apakah sudah ada
          final exists = accepted.any(
            (w) => normalizePhone(w['phone'] ?? '') == normalizePhone(applicantPhone),
          );
          if (!exists) {
            accepted.add({
              'name': applicant['name']?.toString() ?? '',
              'phone': applicant['phone']?.toString() ?? '',
              'ktam': applicant['ktam']?.toString() ?? '',
              'acceptedAt': DateTime.now().toIso8601String(),
            });
          }
          final int kuota = (task['kuotaPekerja'] as num?)?.toInt() ?? 1;
          final bool isFull = accepted.length >= kuota;

          task['acceptedWorkers'] = json.encode(accepted);
          task['workerName'] = accepted.map((w) => w['name']).join(', ');
          task['workerPhone'] = accepted.map((w) => w['phone']).join(', ');
          task['selectedWorkerId'] = applicantPhone;
          task['isWaiting'] = !isFull;
          task['status'] = isFull
              ? 'Sedang dikerjakan'
              : 'Menunggu pekerja (${accepted.length}/$kuota)';
        }
        _webTasks[idx] = task;
        await _saveWebTasks();
        updatedTask = task;
      }
    } else {
      Database db = await database;
      final results = await db.query('tasks', where: 'id = ?', whereArgs: [taskId]);
      if (results.isNotEmpty) {
        final task = Map<String, dynamic>.from(results.first);
        List<dynamic> applicants = [];
        try {
          applicants = json.decode(task['applicants']?.toString() ?? '[]') as List<dynamic>;
        } catch (_) {}
        final applicant = applicants.firstWhere(
          (a) => normalizePhone(a['phone']?.toString() ?? '') == normalizePhone(applicantPhone),
          orElse: () => null,
        );
        if (applicant != null) {
          final accepted = parseAcceptedWorkers(
            task['acceptedWorkers'],
            fallbackWorkerName: task['workerName'],
            fallbackWorkerPhone: task['workerPhone'],
            fallbackWorkerKtam: task['workerKtam'],
          );
          final exists = accepted.any(
            (w) => normalizePhone(w['phone'] ?? '') == normalizePhone(applicantPhone),
          );
          if (!exists) {
            accepted.add({
              'name': applicant['name']?.toString() ?? '',
              'phone': applicant['phone']?.toString() ?? '',
              'ktam': applicant['ktam']?.toString() ?? '',
              'acceptedAt': DateTime.now().toIso8601String(),
            });
          }
          final int kuota = (task['kuotaPekerja'] as num?)?.toInt() ?? 1;
          final bool isFull = accepted.length >= kuota;
          final workerNameStr = accepted.map((w) => w['name']).join(', ');
          final workerPhoneStr = accepted.map((w) => w['phone']).join(', ');
          final statusStr = isFull
              ? 'Sedang dikerjakan'
              : 'Menunggu pekerja (${accepted.length}/$kuota)';

          await db.update(
            'tasks',
            {
              'acceptedWorkers': json.encode(accepted),
              'workerName': workerNameStr,
              'workerPhone': workerPhoneStr,
              'selectedWorkerId': applicantPhone,
              'status': statusStr,
              'isWaiting': isFull ? 0 : 1,
            },
            where: 'id = ?',
            whereArgs: [taskId],
          );
          task['acceptedWorkers'] = json.encode(accepted);
          task['workerName'] = workerNameStr;
          task['workerPhone'] = workerPhoneStr;
          task['status'] = statusStr;
          task['isWaiting'] = !isFull;
          updatedTask = task;
        }
      }
    }
    return updatedTask;
  }

  /// Pekerja langsung mengambil tugas (Mode Bebas) dengan dukungan kuota multi-pekerja
  Future<Map<String, dynamic>> addWorkerDirectly(String taskId, Map<String, dynamic> workerData) async {
    Map<String, dynamic> updatedTask = {};
    final String wPhone = workerData['phone']?.toString() ?? '';
    final String wName = workerData['name']?.toString() ?? 'Pekerja';
    final String wKtam = workerData['ktam']?.toString() ?? '';

    if (kIsWeb) {
      await _initWebStorage();
      final idx = _webTasks.indexWhere((t) => t['id'] == taskId);
      if (idx != -1) {
        final task = Map<String, dynamic>.from(_webTasks[idx]);
        final accepted = parseAcceptedWorkers(
          task['acceptedWorkers'],
          fallbackWorkerName: task['workerName'],
          fallbackWorkerPhone: task['workerPhone'],
          fallbackWorkerKtam: task['workerKtam'],
        );
        final exists = accepted.any(
          (w) => normalizePhone(w['phone'] ?? '') == normalizePhone(wPhone),
        );
        if (!exists) {
          accepted.add({
            'name': wName,
            'phone': wPhone,
            'ktam': wKtam,
            'acceptedAt': DateTime.now().toIso8601String(),
          });
        }
        final int kuota = (task['kuotaPekerja'] as num?)?.toInt() ?? 1;
        final bool isFull = accepted.length >= kuota;

        task['acceptedWorkers'] = json.encode(accepted);
        task['workerName'] = accepted.map((w) => w['name']).join(', ');
        task['workerPhone'] = accepted.map((w) => w['phone']).join(', ');
        task['isWaiting'] = !isFull;
        task['status'] = isFull
            ? 'Sedang dikerjakan'
            : 'Menunggu pekerja (${accepted.length}/$kuota)';

        _webTasks[idx] = task;
        await _saveWebTasks();
        updatedTask = task;
      }
    } else {
      Database db = await database;
      final results = await db.query('tasks', where: 'id = ?', whereArgs: [taskId]);
      if (results.isNotEmpty) {
        final task = Map<String, dynamic>.from(results.first);
        final accepted = parseAcceptedWorkers(
          task['acceptedWorkers'],
          fallbackWorkerName: task['workerName'],
          fallbackWorkerPhone: task['workerPhone'],
          fallbackWorkerKtam: task['workerKtam'],
        );
        final exists = accepted.any(
          (w) => normalizePhone(w['phone'] ?? '') == normalizePhone(wPhone),
        );
        if (!exists) {
          accepted.add({
            'name': wName,
            'phone': wPhone,
            'ktam': wKtam,
            'acceptedAt': DateTime.now().toIso8601String(),
          });
        }
        final int kuota = (task['kuotaPekerja'] as num?)?.toInt() ?? 1;
        final bool isFull = accepted.length >= kuota;
        final workerNameStr = accepted.map((w) => w['name']).join(', ');
        final workerPhoneStr = accepted.map((w) => w['phone']).join(', ');
        final statusStr = isFull
            ? 'Sedang dikerjakan'
            : 'Menunggu pekerja (${accepted.length}/$kuota)';

        await db.update(
          'tasks',
          {
            'acceptedWorkers': json.encode(accepted),
            'workerName': workerNameStr,
            'workerPhone': workerPhoneStr,
            'status': statusStr,
            'isWaiting': isFull ? 0 : 1,
          },
          where: 'id = ?',
          whereArgs: [taskId],
        );
        task['acceptedWorkers'] = json.encode(accepted);
        task['workerName'] = workerNameStr;
        task['workerPhone'] = workerPhoneStr;
        task['status'] = statusStr;
        task['isWaiting'] = !isFull;
        updatedTask = task;
      }
    }
    return updatedTask;
  }

  /// Ambil daftar pelamar untuk tugas tertentu
  Future<List<Map<String, dynamic>>> getApplicantsForTask(String taskId) async {
    List<dynamic> raw = [];
    if (kIsWeb) {
      await _initWebStorage();
      final task = _webTasks.firstWhere(
        (t) => t['id'] == taskId,
        orElse: () => {},
      );
      try {
        final ap = task['applicants'];
        if (ap is String) {
          raw = json.decode(ap) as List<dynamic>;
        } else if (ap is List) {
          raw = List.from(ap);
        }
      } catch (_) {}
    } else {
      Database db = await database;
      final results = await db.query('tasks', where: 'id = ?', whereArgs: [taskId]);
      if (results.isNotEmpty) {
        try {
          raw = json.decode(results.first['applicants']?.toString() ?? '[]') as List<dynamic>;
        } catch (_) {}
      }
    }
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  // ==================== CHAT & MESSAGES API ====================

  Future<void> sendMessage(Map<String, dynamic> msg) async {
    if (kIsWeb) {
      await _initWebStorage();
      _webMessages.add(msg);
      await _saveWebMessages();
    } else {
      Database db = await database;
      await db.insert('messages', msg, conflictAlgorithm: ConflictAlgorithm.replace);
    }
  }

  /// Ambil pesan antara dua pengguna (berdasarkan nomor HP / nama), opsional disaring per taskId
  Future<List<Map<String, dynamic>>> getMessages({
    required String user1Phone,
    required String user1Name,
    required String user2Phone,
    required String user2Name,
    String? taskId,
  }) async {
    final String norm1 = normalizePhone(user1Phone);
    final String norm2 = normalizePhone(user2Phone);

    List<Map<String, dynamic>> allMsgs = [];
    if (kIsWeb) {
      await _initWebStorage();
      allMsgs = List<Map<String, dynamic>>.from(_webMessages);
    } else {
      Database db = await database;
      allMsgs = await db.query('messages', orderBy: 'createdAt ASC');
    }

    return allMsgs.where((m) {
      final sPhone = normalizePhone(m['senderPhone'] ?? '');
      final rPhone = normalizePhone(m['receiverPhone'] ?? '');
      final sName = (m['senderName'] ?? '').toString().trim();
      final rName = (m['receiverName'] ?? '').toString().trim();

      final matchDirection1 = ((norm1.isNotEmpty && sPhone == norm1) || sName == user1Name) &&
                              ((norm2.isNotEmpty && rPhone == norm2) || rName == user2Name);
      final matchDirection2 = ((norm2.isNotEmpty && sPhone == norm2) || sName == user2Name) &&
                              ((norm1.isNotEmpty && rPhone == norm1) || rName == user1Name);

      bool matchTask = true;
      if (taskId != null && taskId.isNotEmpty) {
        matchTask = (m['taskId'] == taskId);
      }

      return (matchDirection1 || matchDirection2) && matchTask;
    }).toList();
  }

  Map<String, dynamic>? findUserByNameSync(String name) {
    final trimName = name.trim().toLowerCase();
    for (var u in _webUsers) {
      if ((u['name'] ?? '').toString().trim().toLowerCase() == trimName) {
        return u;
      }
    }
    for (var u in _initialUsers) {
      if ((u['name'] ?? '').toString().trim().toLowerCase() == trimName) {
        return u;
      }
    }
    return null;
  }

  // ==================== RATING API ====================

  static const String _webRatingsKey = 'jasamu_ratings';

  /// Simpan rating baru untuk pekerja (berdasarkan workerPhone dan/atau workerName).
  Future<void> saveRating({
    required String workerPhone,
    required int rating,
    required String taskId,
    String comment = '',
    String? workerName,
    String? taskTitle,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Ekstrak & normalisasi nomor HP
    final rawPhones = workerPhone
        .split(',')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    final normalizedPhones = rawPhones
        .map((p) => normalizePhone(p))
        .where((p) => p.isNotEmpty)
        .toSet()
        .toList();

    // Jika workerPhone kosong tapi ada workerName, cari nomor HP dari user database
    if (normalizedPhones.isEmpty && workerName != null && workerName.trim().isNotEmpty) {
      final user = findUserByNameSync(workerName);
      if (user != null) {
        final up = normalizePhone(user['phone'] ?? '');
        if (up.isNotEmpty) normalizedPhones.add(up);
      }
    }

    final ratingItem = {
      'taskId': taskId,
      'rating': rating,
      'comment': comment,
      'workerName': workerName ?? '',
      'taskTitle': taskTitle ?? '',
      'timestamp': DateTime.now().toIso8601String(),
    };

    // 2. Simpan rating ke SharedPreferences untuk setiap variasi key nomor HP
    for (var norm in normalizedPhones) {
      final keyVariants = [
        '${_webRatingsKey}_$norm',
        '${_webRatingsKey}_0$norm',
        '${_webRatingsKey}_+62$norm',
      ];
      for (var k in keyVariants) {
        final existing = prefs.getString(k);
        List<Map<String, dynamic>> ratings = [];
        if (existing != null) {
          try {
            final List<dynamic> decoded = json.decode(existing);
            ratings = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
          } catch (_) {}
        }
        ratings.removeWhere((r) => r['taskId'] == taskId);
        ratings.add(ratingItem);
        await prefs.setString(k, json.encode(ratings));
      }
    }

    // 3. Simpan juga berdasarkan workerName untuk pencarian alternatif
    if (workerName != null && workerName.trim().isNotEmpty) {
      final nameKey = '${_webRatingsKey}_name_${workerName.trim().toLowerCase()}';
      final existing = prefs.getString(nameKey);
      List<Map<String, dynamic>> ratings = [];
      if (existing != null) {
        try {
          final List<dynamic> decoded = json.decode(existing);
          ratings = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
        } catch (_) {}
      }
      ratings.removeWhere((r) => r['taskId'] == taskId);
      ratings.add(ratingItem);
      await prefs.setString(nameKey, json.encode(ratings));
    }

    // 4. Update rating langsung pada task di memory & DB agar tersimpan permanen di task
    if (taskId.isNotEmpty) {
      if (kIsWeb) {
        await _initWebStorage();
        final idx = _webTasks.indexWhere((t) => t['id'] == taskId);
        if (idx != -1) {
          _webTasks[idx]['rating'] = rating;
          _webTasks[idx]['ratingComment'] = comment;
          await _saveWebTasks();
        }
      } else {
        try {
          Database db = await database;
          await db.update(
            'tasks',
            {'rating': rating, 'ratingComment': comment},
            where: 'id = ?',
            whereArgs: [taskId],
          );
        } catch (_) {}
      }
    }
  }

  /// Ambil semua rating untuk pekerja tertentu (bisa dicocokkan via phone maupun nama).
  Future<List<Map<String, dynamic>>> getRatings(String workerPhone, {String? workerName}) async {
    final prefs = await SharedPreferences.getInstance();
    final norm = normalizePhone(workerPhone);
    final Set<String> keysToTry = {};

    if (norm.isNotEmpty) {
      keysToTry.add('${_webRatingsKey}_$norm');
      keysToTry.add('${_webRatingsKey}_0$norm');
      keysToTry.add('${_webRatingsKey}_+62$norm');
      keysToTry.add('${_webRatingsKey}_$workerPhone');
    }

    if (workerName != null && workerName.trim().isNotEmpty) {
      keysToTry.add('${_webRatingsKey}_name_${workerName.trim().toLowerCase()}');
    }

    final Map<String, Map<String, dynamic>> byTaskId = {};

    for (var key in keysToTry) {
      final existing = prefs.getString(key);
      if (existing != null) {
        try {
          final List<dynamic> decoded = json.decode(existing);
          for (var item in decoded) {
            final map = Map<String, dynamic>.from(item);
            final tid = (map['taskId'] ?? '').toString();
            if (tid.isNotEmpty) {
              byTaskId[tid] = map;
            } else {
              byTaskId['idx_${byTaskId.length}'] = map;
            }
          }
        } catch (_) {}
      }
    }

    // Fallback: periksa juga tugas-tugas selesai di DB jika ada task ber-rating
    final tasks = await getTasks();
    for (var t in tasks) {
      final tid = (t['id'] ?? '').toString();
      if (tid.isNotEmpty && t['rating'] != null && !byTaskId.containsKey(tid)) {
        bool matches = false;
        // Cek acceptedWorkers
        final accepted = parseAcceptedWorkers(
          t['acceptedWorkers'],
          fallbackWorkerName: t['workerName'],
          fallbackWorkerPhone: t['workerPhone'],
        );
        for (var w in accepted) {
          final wp = normalizePhone(w['phone'] ?? '');
          final wn = (w['name'] ?? '').toString().trim().toLowerCase();
          if ((norm.isNotEmpty && wp == norm) ||
              (workerName != null && workerName.trim().isNotEmpty && wn == workerName.trim().toLowerCase())) {
            matches = true;
            break;
          }
        }
        if (!matches && norm.isNotEmpty) {
          final wPhones = (t['workerPhone'] ?? '').toString().split(',').map((p) => normalizePhone(p)).toList();
          if (wPhones.contains(norm)) matches = true;
        }
        if (!matches && workerName != null && workerName.trim().isNotEmpty) {
          final wn = (t['workerName'] ?? '').toString().toLowerCase();
          if (wn.contains(workerName.trim().toLowerCase())) matches = true;
        }

        if (matches) {
          byTaskId[tid] = {
            'taskId': tid,
            'rating': (t['rating'] as num?)?.toInt() ?? 5,
            'comment': t['ratingComment']?.toString() ?? '',
            'workerName': t['workerName']?.toString() ?? '',
            'taskTitle': t['title']?.toString() ?? '',
            'timestamp': t['tanggal']?.toString() ?? '',
          };
        }
      }
    }

    return byTaskId.values.toList();
  }

  /// Hitung rata-rata rating. Return null jika belum ada rating.
  Future<double?> getAverageRating(String workerPhone, {String? workerName}) async {
    final ratings = await getRatings(workerPhone, workerName: workerName);
    if (ratings.isEmpty) return null;
    final total = ratings.fold<int>(0, (sum, r) => sum + ((r['rating'] as int?) ?? 0));
    return total / ratings.length;
  }

  /// Cek apakah task sudah pernah di-rating
  Future<bool> hasRated(String workerPhone, String taskId, {String? workerName}) async {
    final ratings = await getRatings(workerPhone, workerName: workerName);
    return ratings.any((r) => r['taskId'] == taskId);
  }

  /// Hitung total tugas yang sudah diselesaikan oleh pekerja ini
  Future<int> getCompletedTaskCount(String workerPhone, {String? workerName}) async {
    final completed = await getCompletedTasksForWorker(workerPhone, workerName: workerName);
    return completed.length;
  }

  /// Ambil daftar tugas yang sudah diselesaikan oleh pekerja ini
  Future<List<Map<String, dynamic>>> getCompletedTasksForWorker(
    String workerPhone, {
    String? workerName,
  }) async {
    final tasks = await getTasks();
    final normPhone = normalizePhone(workerPhone);
    final trimName = (workerName ?? '').trim().toLowerCase();

    final List<Map<String, dynamic>> results = [];

    for (var t in tasks) {
      final String status = (t['status'] ?? '').toString();
      if (status == 'Selesai') {
        bool isMyTask = false;

        // 1. Cek acceptedWorkers
        final accepted = parseAcceptedWorkers(
          t['acceptedWorkers'],
          fallbackWorkerName: t['workerName'],
          fallbackWorkerPhone: t['workerPhone'],
          fallbackWorkerKtam: t['workerKtam'],
        );

        for (var w in accepted) {
          final wp = normalizePhone(w['phone'] ?? '');
          final wn = (w['name'] ?? '').toString().trim().toLowerCase();
          if ((normPhone.isNotEmpty && wp == normPhone) ||
              (trimName.isNotEmpty && wn == trimName)) {
            isMyTask = true;
            break;
          }
        }

        // 2. Fallback cek workerPhone string
        if (!isMyTask && normPhone.isNotEmpty) {
          final wPhoneStr = (t['workerPhone'] ?? '').toString();
          final phones = wPhoneStr.split(',').map((p) => normalizePhone(p)).toList();
          if (phones.contains(normPhone)) {
            isMyTask = true;
          }
        }

        // 3. Fallback cek workerName string
        if (!isMyTask && trimName.isNotEmpty) {
          final wNameStr = (t['workerName'] ?? '').toString().toLowerCase();
          if (wNameStr.contains(trimName)) {
            isMyTask = true;
          }
        }

        if (isMyTask) {
          results.add(Map<String, dynamic>.from(t));
        }
      }
    }

    return results;
  }

  /// Ambil daftar percakapan aktif untuk pengguna yang sedang login
  Future<List<Map<String, dynamic>>> getChatListForUser({
    required String userPhone,
    required String userName,
  }) async {
    final String normUser = normalizePhone(userPhone);

    List<Map<String, dynamic>> allMsgs = [];
    if (kIsWeb) {
      await _initWebStorage();
      allMsgs = List<Map<String, dynamic>>.from(_webMessages);
    } else {
      Database db = await database;
      allMsgs = await db.query('messages', orderBy: 'createdAt ASC');
    }

    // Filter pesan yang melibatkan user ini
    final userMsgs = allMsgs.where((m) {
      final sPhone = normalizePhone(m['senderPhone'] ?? '');
      final rPhone = normalizePhone(m['receiverPhone'] ?? '');
      final sName = (m['senderName'] ?? '').toString().trim();
      final rName = (m['receiverName'] ?? '').toString().trim();

      return (normUser.isNotEmpty && (sPhone == normUser || rPhone == normUser)) ||
             (sName == userName || rName == userName);
    }).toList();

    // Grouping berdasarkan lawan bicara + taskId
    final Map<String, Map<String, dynamic>> chatGroups = {};

    for (var m in userMsgs) {
      final sPhone = normalizePhone(m['senderPhone'] ?? '');
      final sName = (m['senderName'] ?? '').toString().trim();

      final bool isMe = (normUser.isNotEmpty && sPhone == normUser) || (sName == userName);

      final otherName = isMe ? (m['receiverName'] ?? 'Pengguna') : (m['senderName'] ?? 'Pengguna');
      final otherPhone = isMe ? (m['receiverPhone'] ?? '') : (m['senderPhone'] ?? '');
      final taskId = m['taskId'] ?? '';

      final groupKey = '$otherName-$otherPhone-$taskId';

      chatGroups[groupKey] = {
        'contactName': otherName,
        'contactPhone': otherPhone,
        'taskId': taskId,
        'taskTitle': m['taskTitle'] ?? 'Pekerjaan',
        'taskPrice': m['taskPrice'] ?? '',
        'lastMessage': m['text'] ?? '',
        'lastTime': m['time'] ?? '',
        'createdAt': m['createdAt'] ?? '',
      };
    }

    final resultList = chatGroups.values.toList();
    resultList.sort((a, b) => (b['createdAt'] ?? '').toString().compareTo((a['createdAt'] ?? '').toString()));
    return resultList;
  }

  // ==================== NOTIFIKASI API ====================

  static const String _webNotifsKey = 'jasamu_notifications';

  Future<List<Map<String, dynamic>>> getNotifications(String userPhone) async {
    final prefs = await SharedPreferences.getInstance();
    final String norm = normalizePhone(userPhone);
    final String key = '${_webNotifsKey}_$norm';
    final String? str = prefs.getString(key);
    if (str == null) return [];
    try {
      final List<dynamic> decoded = json.decode(str);
      return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveNotifications(String userPhone, List<Map<String, dynamic>> notifs) async {
    final prefs = await SharedPreferences.getInstance();
    final String norm = normalizePhone(userPhone);
    final String key = '${_webNotifsKey}_$norm';
    await prefs.setString(key, json.encode(notifs));
  }

  Future<void> addNotification({
    required String targetPhone,
    required String title,
    required String body,
    required String type,
    String? taskId,
  }) async {
    if (targetPhone.isEmpty) return;
    final notifs = await getNotifications(targetPhone);
    notifs.insert(0, {
      'id': 'NOTIF-${DateTime.now().millisecondsSinceEpoch}',
      'title': title,
      'body': body,
      'type': type,
      'taskId': taskId,
      'isRead': false,
      'time': DateTime.now().toIso8601String(),
    });
    await saveNotifications(targetPhone, notifs);
  }
}


/// Helper umum untuk format Rupiah (contoh: 300000 -> "Rp 300.000")
String formatRupiah(dynamic amount) {
  if (amount == null) return 'Rp 0';
  if (amount is String && amount.startsWith('Rp')) return amount;
  int val = 0;
  if (amount is num) {
    val = amount.toInt();
  } else {
    val = int.tryParse(amount.toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  }
  String str = val.toString();
  RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
  String result = str.replaceAllMapped(reg, (Match m) => '${m[1]}.');
  return 'Rp $result';
}
