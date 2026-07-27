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
    },
  ];

  // Default / Mock Tasks Awal jika belum ada di database/storage
  static final List<Map<String, dynamic>> _initialTasks = [
    {
      'id': 'TASK-1',
      'title': 'Antar Barang',
      'kategori': 'Antar Barang',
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
    },
    {
      'id': 'TASK-2',
      'title': 'Bersih Rumah',
      'kategori': 'Bersih-Bersih Rumah',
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
    return await openDatabase(
      path,
      version: 6,
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE tasks(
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
        }
        if (oldVersion < 3) {
          try {
            await db.execute('ALTER TABLE users ADD COLUMN saldo INTEGER DEFAULT 0');
          } catch (_) {}
        }
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE messages(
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
      },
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
        address TEXT,
        saldo INTEGER DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE tasks(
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
        proofPhotoPath TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE messages(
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
            return u;
          }
        }
      }

      if (results.isNotEmpty) {
        return results.first;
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
        return user;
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

      if (results.isNotEmpty) {
        return results.first;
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
        return Map<String, dynamic>.from(results.first);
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
    };
    final Map<String, dynamic> dbMap = {};
    task.forEach((key, value) {
      if (validColumns.contains(key)) {
        dbMap[key] = value;
      }
    });
    dbMap['isWaiting'] = (task['isWaiting'] == true || task['isWaiting'] == 1) ? 1 : 0;
    return dbMap;
  }

  Future<List<Map<String, dynamic>>> getTasks() async {
    if (kIsWeb) {
      await _initWebStorage();
      return List<Map<String, dynamic>>.from(_webTasks);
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
      return results.map((t) {
        final map = Map<String, dynamic>.from(t);
        map['isWaiting'] = (map['isWaiting'] == 1 || map['isWaiting'] == true);
        return map;
      }).toList();
    }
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

  // ==================== RATING API ====================

  static const String _webRatingsKey = 'jasamu_ratings';

  /// Simpan rating baru untuk pekerja (berdasarkan workerPhone).
  Future<void> saveRating({
    required String workerPhone,
    required int rating,
    required String taskId,
    String comment = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = '${_webRatingsKey}_$workerPhone';
    final String? existing = prefs.getString(key);

    List<Map<String, dynamic>> ratings = [];
    if (existing != null) {
      final List<dynamic> decoded = json.decode(existing);
      ratings = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    }

    // Cegah double rating untuk task yang sama
    ratings.removeWhere((r) => r['taskId'] == taskId);
    ratings.add({
      'taskId': taskId,
      'rating': rating,
      'comment': comment,
      'timestamp': DateTime.now().toIso8601String(),
    });

    await prefs.setString(key, json.encode(ratings));
  }

  /// Ambil semua rating untuk pekerja tertentu.
  Future<List<Map<String, dynamic>>> getRatings(String workerPhone) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = '${_webRatingsKey}_$workerPhone';
    final String? existing = prefs.getString(key);
    if (existing == null) return [];
    final List<dynamic> decoded = json.decode(existing);
    return decoded.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  /// Hitung rata-rata rating. Return null jika belum ada rating.
  Future<double?> getAverageRating(String workerPhone) async {
    final ratings = await getRatings(workerPhone);
    if (ratings.isEmpty) return null;
    final total = ratings.fold<int>(0, (sum, r) => sum + ((r['rating'] as int?) ?? 0));
    return total / ratings.length;
  }

  /// Cek apakah task sudah pernah di-rating
  Future<bool> hasRated(String workerPhone, String taskId) async {
    final ratings = await getRatings(workerPhone);
    return ratings.any((r) => r['taskId'] == taskId);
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
