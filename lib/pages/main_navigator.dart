import 'package:flutter/material.dart';
import 'beranda_page.dart';
import 'beranda_pemberi_kerja_page.dart';
import 'aktifitas_page.dart';
import 'chat_list_page.dart';
import 'profil_page.dart';
import 'formulir_jasa_page.dart';
import '../widgets/rating_dialog.dart';
import 'auth/login_page.dart';

import '../database/db_helper.dart';

class MainNavigator extends StatefulWidget {
  final Map<String, dynamic> userData;
  const MainNavigator({super.key, required this.userData});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _selectedIndex = 0;
  bool _isMitraMode = false;

  // Local user data — can be updated by PengaturanAkunPage
  late Map<String, dynamic> _userData;

  // Daftar tugas aktif yang dikelola oleh MainNavigator (shared state)
  List<Map<String, dynamic>> _tugasList = [];
  List<Map<String, dynamic>> _aktivitasList = [];
  List<Map<String, dynamic>> _notifikasiList = [];
  int _saldo = 0;
  bool _isLoadingTasks = true;
  int _profilRefreshTrigger = 0;

  String _formatRupiah(int amount) {
    String s = amount.toString();
    String result = '';
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) result = '.$result';
      result = s[i] + result;
      count++;
    }
    return 'Rp $result';
  }

  @override
  void initState() {
    super.initState();
    _userData = Map<String, dynamic>.from(widget.userData);
    _loadPersistedTasks();
  }

  void _onUserUpdated(Map<String, dynamic> updated) {
    setState(() {
      _userData = Map<String, dynamic>.from(updated);
    });
  }

  void _onLogout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  Future<void> _loadPersistedTasks() async {
    try {
      final phone =
          _userData['phone']?.toString() ??
          widget.userData['phone']?.toString() ??
          '';
      final name =
          _userData['name']?.toString() ??
          widget.userData['name']?.toString() ??
          '';
      final normPhone = DbHelper.normalizePhone(phone);
      final tasks = await DbHelper().getTasks();
      final userSaldo = await DbHelper().getUserSaldo(phone);
      final notifs = await DbHelper().getNotifications(phone);

      if (mounted) {
        setState(() {
          _saldo = userSaldo;
          _tugasList = tasks;
          _notifikasiList = notifs;

          // Filter aktivitas khusus akun ini (baik sebagai pekerja maupun pemberi kerja)
          _aktivitasList = tasks
              .where((t) {
                final tWorkerPhone = DbHelper.normalizePhone(
                  t['workerPhone']?.toString() ?? '',
                );
                final tEmployerPhone = DbHelper.normalizePhone(
                  t['employerPhone']?.toString() ?? '',
                );
                final tWorkerName = (t['workerName'] ?? '').toString().trim();
                final tClient = (t['client'] ?? '').toString().trim();

                final accepted = DbHelper.parseAcceptedWorkers(
                  t['acceptedWorkers'],
                  fallbackWorkerName: t['workerName'],
                  fallbackWorkerPhone: t['workerPhone'],
                  fallbackWorkerKtam: t['workerKtam'],
                );
                final inAccepted = accepted.any(
                  (w) => (normPhone.isNotEmpty && DbHelper.normalizePhone(w['phone'] ?? '') == normPhone) ||
                         (name.isNotEmpty && (w['name'] ?? '').toString().trim() == name),
                );

                final isWorker = inAccepted ||
                    (normPhone.isNotEmpty && tWorkerPhone.contains(normPhone)) ||
                    (name.isNotEmpty && tWorkerName.contains(name));
                final isClient =
                    (normPhone.isNotEmpty && tEmployerPhone == normPhone) ||
                    (name.isNotEmpty && tClient == name);
                final hasActiveStatus =
                    t['status'] == 'Sedang dikerjakan' ||
                    t['status'] == 'Proses' ||
                    t['status'] == 'Selesai' ||
                    (isWorker && inAccepted);
                return (isWorker || isClient) && hasActiveStatus;
              })
              .map((t) {
                final map = Map<String, dynamic>.from(t);
                if (map['status'] == 'Sedang dikerjakan' || (map['status'] ?? '').toString().startsWith('Menunggu pekerja')) {
                  map['status'] = 'Proses';
                }
                return map;
              })
              .toList();

          _isLoadingTasks = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingTasks = false);
      }
    }
  }

  void _onMarkNotifRead(int index) async {
    final phone =
        _userData['phone']?.toString() ??
        widget.userData['phone']?.toString() ??
        '';
    setState(() {
      if (index >= 0 && index < _notifikasiList.length) {
        _notifikasiList[index]['isRead'] = true;
      }
    });
    if (phone.isNotEmpty) {
      await DbHelper().saveNotifications(phone, _notifikasiList);
    }
  }

  void _onClearNotif() async {
    final phone =
        _userData['phone']?.toString() ??
        widget.userData['phone']?.toString() ??
        '';
    setState(() {
      _notifikasiList.clear();
    });
    if (phone.isNotEmpty) {
      await DbHelper().saveNotifications(phone, []);
    }
  }

  Future<void> _saveTasksToDb() async {
    await DbHelper().saveTasks(_tugasList);
    final phone =
        _userData['phone']?.toString() ?? widget.userData['phone']?.toString();
    if (phone != null && phone.isNotEmpty) {
      await DbHelper().saveUserSaldo(phone, _saldo);
    }
  }

  Color get _activeColor =>
      _isMitraMode ? const Color(0xFFEA580C) : const Color(0xFF2563EB);

  void _toggleMode() {
    setState(() {
      _isMitraMode = !_isMitraMode;
      _selectedIndex = 0;
    });
  }

  void _addTugas(Map<String, dynamic> tugas) {
    setState(() {
      final newTugas = Map<String, dynamic>.from(tugas);
      if (newTugas['id'] == null) {
        newTugas['id'] = 'TASK-${DateTime.now().millisecondsSinceEpoch}';
      }
      newTugas['client'] =
          _userData['name'] ?? widget.userData['name'] ?? 'Pemberi Kerja';
      newTugas['employerPhone'] =
          _userData['phone'] ?? widget.userData['phone'] ?? '';
      newTugas['status'] = 'Menunggu pekerja';
      newTugas['isWaiting'] = true;
      newTugas['kuotaPekerja'] = (tugas['kuotaPekerja'] as num?)?.toInt() ?? 1;
      newTugas['acceptedWorkers'] = '[]';

      final ktam =
          (_userData['ktamPhotoPath'] ?? widget.userData['ktamPhotoPath'])
              ?.toString() ??
          '';
      if (ktam.isNotEmpty) {
        newTugas['employerKtam'] = ktam;
      }

      // Pastikan applicants selalu list JSON string untuk DB
      if (newTugas['applicants'] is List) {
        newTugas['applicants'] = '[]';
      }

      _tugasList.insert(0, newTugas);
    });
    _saveTasksToDb();
  }

  void _deleteTugas(dynamic taskIdentifier) async {
    String? targetId;
    Map<String, dynamic>? targetTask;

    if (taskIdentifier is String) {
      targetId = taskIdentifier;
      final idx = _tugasList.indexWhere((t) => t['id'] == targetId);
      if (idx != -1) targetTask = _tugasList[idx];
    } else if (taskIdentifier is Map) {
      targetId = taskIdentifier['id']?.toString();
      targetTask = Map<String, dynamic>.from(taskIdentifier);
    } else if (taskIdentifier is int) {
      if (taskIdentifier >= 0 && taskIdentifier < _tugasList.length) {
        targetTask = _tugasList[taskIdentifier];
        targetId = targetTask['id']?.toString();
      }
    }

    int tIndex = _tugasList.indexWhere((t) =>
        (targetId != null && t['id'] == targetId) ||
        (targetTask != null &&
            t['title'] == targetTask['title'] &&
            t['time'] == targetTask['time']));

    if (tIndex != -1) {
      targetTask ??= _tugasList[tIndex];
      targetId ??= targetTask['id']?.toString();
    }

    if (targetTask == null && targetId == null) return;

    final String taskTitle = targetTask?['title']?.toString() ?? 'Pekerjaan';
    final accepted = DbHelper.parseAcceptedWorkers(
      targetTask?['acceptedWorkers'],
      fallbackWorkerName: targetTask?['workerName'],
      fallbackWorkerPhone: targetTask?['workerPhone'],
    );

    // Kirim notifikasi pembatalan ke semua pekerja yang sudah ambil/terima
    for (var w in accepted) {
      final wPhone = DbHelper.normalizePhone(w['phone']?.toString() ?? '');
      if (wPhone.isNotEmpty) {
        await DbHelper().addNotification(
          targetPhone: wPhone,
          title: 'Pekerjaan Dibatalkan',
          body:
              'Pekerjaan "$taskTitle" telah dibatalkan & dihapus oleh pemberi kerja.',
          type: 'batal',
          taskId: targetId ?? '',
        );
      }
    }

    setState(() {
      if (tIndex != -1) {
        _tugasList.removeAt(tIndex);
      } else if (targetId != null) {
        _tugasList.removeWhere((t) => t['id'] == targetId);
      }

      if (targetId != null) {
        _aktivitasList.removeWhere((a) => a['id'] == targetId);
      } else if (targetTask != null) {
        _aktivitasList.removeWhere((a) =>
            a['title'] == targetTask?['title'] &&
            a['time'] == targetTask?['time']);
      }
    });

    await _saveTasksToDb();
  }

  void _batalTugasPekerja(dynamic taskIdentifier) async {
    String? taskId;
    Map<String, dynamic>? targetTask;

    if (taskIdentifier is String) {
      taskId = taskIdentifier;
      final idx = _tugasList.indexWhere((t) => t['id'] == taskId);
      if (idx != -1) targetTask = _tugasList[idx];
    } else if (taskIdentifier is Map) {
      taskId = taskIdentifier['id']?.toString();
      targetTask = Map<String, dynamic>.from(taskIdentifier);
    } else if (taskIdentifier is int) {
      if (taskIdentifier >= 0 && taskIdentifier < _aktivitasList.length) {
        targetTask = _aktivitasList[taskIdentifier];
        taskId = targetTask['id']?.toString();
      }
    }

    int tIndex = _tugasList.indexWhere((t) =>
        (taskId != null && t['id'] == taskId) ||
        (targetTask != null &&
            t['title'] == targetTask['title'] &&
            t['time'] == targetTask['time']));

    if (tIndex != -1) {
      targetTask ??= _tugasList[tIndex];
      taskId ??= targetTask['id']?.toString();
    }

    final String myPhone = DbHelper.normalizePhone(
      _userData['phone']?.toString() ??
          widget.userData['phone']?.toString() ??
          '',
    );
    final String myName =
        _userData['name'] ?? widget.userData['name'] ?? 'Pekerja';
    final String employerPhone = DbHelper.normalizePhone(
      targetTask?['employerPhone']?.toString() ?? '',
    );
    final String taskTitle = targetTask?['title']?.toString() ?? 'Pekerjaan';

    setState(() {
      if (tIndex != -1) {
        final t = _tugasList[tIndex];
        final int kuota = (t['kuotaPekerja'] as num?)?.toInt() ?? 1;
        final accepted = DbHelper.parseAcceptedWorkers(
          t['acceptedWorkers'],
          fallbackWorkerName: t['workerName'],
          fallbackWorkerPhone: t['workerPhone'],
        );

        accepted.removeWhere((w) {
          final p = DbHelper.normalizePhone(w['phone']?.toString() ?? '');
          final n = (w['name'] ?? '').toString().trim();
          return (myPhone.isNotEmpty && p == myPhone) ||
              (myName.isNotEmpty && n == myName);
        });

        t['acceptedWorkers'] = accepted;
        t['workerName'] = accepted.map((w) => w['name']).join(', ');
        t['workerPhone'] = accepted.map((w) => w['phone']).join(', ');
        t['isWaiting'] = accepted.length < kuota;
        t['status'] = accepted.isEmpty
            ? 'Menunggu pekerja'
            : (accepted.length < kuota
                ? 'Menunggu pekerja (${accepted.length}/$kuota)'
                : 'Sedang dikerjakan');
      }

      // Hapus dari aktivitas pekerja
      if (taskId != null) {
        _aktivitasList.removeWhere((a) => a['id'] == taskId);
      } else if (targetTask != null) {
        _aktivitasList.removeWhere((a) =>
            a['title'] == targetTask?['title'] &&
            a['time'] == targetTask?['time']);
      }
    });

    await _saveTasksToDb();

    // Notifikasi ke pemberi kerja
    if (employerPhone.isNotEmpty) {
      await DbHelper().addNotification(
        targetPhone: employerPhone,
        title: 'Pekerja Membatalkan Tugas',
        body:
            '$myName membatalkan pengerjaan tugas "$taskTitle". Pekerjaan kembali dibuka untuk pelamar lain.',
        type: 'batal',
        taskId: taskId ?? '',
      );
    }
  }

  void _editTugas(int index, Map<String, dynamic> updatedTugas) {
    setState(() {
      if (index >= 0 && index < _tugasList.length) {
        _tugasList[index] = updatedTugas;
        String? id = updatedTugas['id'];
        if (id != null) {
          int aktIdx = _aktivitasList.indexWhere((a) => a['id'] == id);
          if (aktIdx != -1) {
            _aktivitasList[aktIdx]['title'] = updatedTugas['title'];
            _aktivitasList[aktIdx]['price'] = updatedTugas['price'];
            _aktivitasList[aktIdx]['detail'] = updatedTugas['detail'];
          }
        }
      }
    });
    _saveTasksToDb();
  }

  void _ambilPekerjaan(Map<String, dynamic> tugas) async {
    final String workerName =
        _userData['name'] ?? widget.userData['name'] ?? 'Pekerja';
    final String workerPhone =
        _userData['phone'] ?? widget.userData['phone'] ?? '';
    final String employerPhone = tugas['employerPhone']?.toString() ?? '';
    final String taskTitle = tugas['title']?.toString() ?? 'Pekerjaan';
    final String taskId = tugas['id']?.toString() ?? '';

    setState(() {
      int index = _tugasList.indexWhere(
        (t) =>
            (taskId.isNotEmpty && t['id'] == taskId) ||
            (t['title'] == tugas['title'] && t['time'] == tugas['time']),
      );

      if (index != -1) {
        final t = _tugasList[index];
        final int kuota = (t['kuotaPekerja'] as num?)?.toInt() ?? 1;
        final accepted = DbHelper.parseAcceptedWorkers(
          t['acceptedWorkers'],
          fallbackWorkerName: t['workerName'],
          fallbackWorkerPhone: t['workerPhone'],
          fallbackWorkerKtam: t['workerKtam'],
        );

        final ktam = (_userData['ktamPhotoPath'] ?? widget.userData['ktamPhotoPath'])?.toString() ?? '';
        final normPhone = DbHelper.normalizePhone(workerPhone);
        final exists = accepted.any((w) => DbHelper.normalizePhone(w['phone'] ?? '') == normPhone);

        if (!exists) {
          accepted.add({
            'name': workerName,
            'phone': workerPhone,
            'ktam': ktam,
            'acceptedAt': DateTime.now().toIso8601String(),
          });
        }

        final bool isFull = accepted.length >= kuota;
        t['acceptedWorkers'] = accepted;
        t['workerName'] = accepted.map((w) => w['name']).join(', ');
        t['workerPhone'] = accepted.map((w) => w['phone']).join(', ');
        if (ktam.isNotEmpty) {
          t['workerKtam'] = ktam;
        }
        t['isWaiting'] = !isFull;
        t['status'] = isFull ? 'Sedang dikerjakan' : 'Menunggu pekerja (${accepted.length}/$kuota)';

        final activeTask = Map<String, dynamic>.from(t);
        activeTask['status'] = 'Proses';

        int aktIndex = _aktivitasList.indexWhere(
          (a) =>
              (taskId.isNotEmpty && a['id'] == taskId) ||
              (a['title'] == tugas['title'] && a['time'] == tugas['time']),
        );
        if (aktIndex == -1) {
          _aktivitasList.insert(0, activeTask);
        } else {
          _aktivitasList[aktIndex] = activeTask;
        }
      }
    });
    _saveTasksToDb();

    // 1. Kirim notifikasi ke pemberi kerja (Diambil & Dalam Proses)
    if (employerPhone.isNotEmpty) {
      await DbHelper().addNotification(
        targetPhone: employerPhone,
        title: 'Pekerjaan Diambil!',
        body: '$workerName telah mengambil pekerjaan "$taskTitle".',
        type: 'ambil',
        taskId: taskId,
      );
      await DbHelper().addNotification(
        targetPhone: employerPhone,
        title: 'Pekerjaan Dalam Proses',
        body:
            'Pekerjaan "$taskTitle" saat ini sedang dalam proses pengerjaan oleh $workerName.',
        type: 'proses',
        taskId: taskId,
      );
    }

    // 2. Kirim notifikasi ke pekerja sendiri (Diambil & Dalam Proses)
    if (workerPhone.isNotEmpty) {
      await DbHelper().addNotification(
        targetPhone: workerPhone,
        title: 'Pekerjaan Berhasil Diambil',
        body: 'Kamu telah mengambil pekerjaan "$taskTitle".',
        type: 'ambil',
        taskId: taskId,
      );
      await DbHelper().addNotification(
        targetPhone: workerPhone,
        title: 'Pekerjaan Dalam Proses',
        body:
            'Pekerjaan "$taskTitle" sedang dalam proses pengerjaan. Silakan selesaikan tepat waktu.',
        type: 'proses',
        taskId: taskId,
      );
    }

    // Reload notifikasi lokal
    final myPhone = workerPhone;
    if (myPhone.isNotEmpty) {
      final notifs = await DbHelper().getNotifications(myPhone);
      if (mounted) {
        setState(() {
          _notifikasiList = notifs;
        });
      }
    }
  }

  void _selesaikanPekerjaan(
    dynamic taskIdentifier, {
    String? proofPhotoPath,
  }) async {
    Map<String, dynamic>? targetTask;
    int tugasIdx = -1;
    int aktIdx = -1;

    if (taskIdentifier is String) {
      tugasIdx = _tugasList.indexWhere((t) => t['id'] == taskIdentifier);
      aktIdx = _aktivitasList.indexWhere((a) => a['id'] == taskIdentifier);
      if (tugasIdx != -1) {
        targetTask = _tugasList[tugasIdx];
      } else if (aktIdx != -1) {
        targetTask = _aktivitasList[aktIdx];
      }
    } else if (taskIdentifier is int) {
      if (taskIdentifier >= 0 && taskIdentifier < _aktivitasList.length) {
        aktIdx = taskIdentifier;
        targetTask = _aktivitasList[taskIdentifier];
        tugasIdx = _tugasList.indexWhere(
          (t) =>
              t['id'] == targetTask?['id'] ||
              (t['title'] == targetTask?['title'] &&
                  t['time'] == targetTask?['time']),
        );
      }
    } else if (taskIdentifier is Map) {
      targetTask = Map<String, dynamic>.from(taskIdentifier);
      String id = targetTask['id'] ?? '';
      tugasIdx = _tugasList.indexWhere(
        (t) =>
            (id.isNotEmpty && t['id'] == id) ||
            (t['title'] == targetTask?['title'] &&
                t['time'] == targetTask?['time']),
      );
      aktIdx = _aktivitasList.indexWhere(
        (a) =>
            (id.isNotEmpty && a['id'] == id) ||
            (a['title'] == targetTask?['title'] &&
                a['time'] == targetTask?['time']),
      );
    }

    if (targetTask == null) return;

    final String metode =
        targetTask['metodePembayaran']?.toString() ??
        targetTask['metode']?.toString() ??
        'Tunai';
    final String priceStr = (targetTask['price'] ?? '0').toString().replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    final int priceInt = int.tryParse(priceStr) ?? 0;

    final myPhone = DbHelper.normalizePhone(
      _userData['phone']?.toString() ??
          widget.userData['phone']?.toString() ??
          '',
    );
    final empPhone = DbHelper.normalizePhone(
      targetTask['employerPhone']?.toString() ?? '',
    );
    final accepted = DbHelper.parseAcceptedWorkers(
      targetTask['acceptedWorkers'],
      fallbackWorkerName: targetTask['workerName'],
      fallbackWorkerPhone: targetTask['workerPhone'],
      fallbackWorkerKtam: targetTask['workerKtam'],
    );
    String wName = targetTask['workerName']?.toString() ?? '';
    String wPhone = targetTask['workerPhone']?.toString() ?? '';
    if (wPhone.isEmpty && accepted.isNotEmpty) {
      wPhone = accepted.map((w) => w['phone']).where((p) => p != null && p.toString().isNotEmpty).join(', ');
    }
    if (wName.isEmpty && accepted.isNotEmpty) {
      wName = accepted.map((w) => w['name']).where((n) => n != null && n.toString().isNotEmpty).join(', ');
    }
    if (wName.isEmpty) wName = 'Pekerja';
    final workerPhone = DbHelper.normalizePhone(wPhone);

    // Cek status KTAM pekerja untuk menentukan potongan pajak aplikasi (10% Umum / 5% KTAM)
    final bool workerHasKtam = (targetTask['workerKtam']?.toString().isNotEmpty ?? false) ||
        DbHelper().isUserMuhammadiyahByNameOrPhone(name: wName, phone: workerPhone) ||
        (myPhone.isNotEmpty && myPhone == workerPhone && ((_userData['ktamPhotoPath'] ?? widget.userData['ktamPhotoPath'])?.toString().isNotEmpty ?? false));
    final double taxRate = workerHasKtam ? 0.05 : 0.10;
    final int taxAmount = (priceInt * taxRate).round();
    final int netEarnings = priceInt - taxAmount;

    // 1. Update status tugas & simpan foto bukti serta rincian pajak ke task data
    setState(() {
      if (tugasIdx != -1) {
        _tugasList[tugasIdx]['status'] = 'Selesai';
        _tugasList[tugasIdx]['isWaiting'] = false;
        _tugasList[tugasIdx]['taxRate'] = taxRate;
        _tugasList[tugasIdx]['taxAmount'] = taxAmount;
        _tugasList[tugasIdx]['netEarnings'] = netEarnings;
        if ((_tugasList[tugasIdx]['workerPhone']?.toString().isEmpty ?? true) && workerPhone.isNotEmpty) {
          _tugasList[tugasIdx]['workerPhone'] = workerPhone;
        }
        if ((_tugasList[tugasIdx]['workerName']?.toString().isEmpty ?? true) && wName.isNotEmpty && wName != 'Pekerja') {
          _tugasList[tugasIdx]['workerName'] = wName;
        }
        if (proofPhotoPath != null && proofPhotoPath.isNotEmpty) {
          _tugasList[tugasIdx]['proofPhotoPath'] = proofPhotoPath;
        }
      }
      if (aktIdx != -1) {
        _aktivitasList[aktIdx]['status'] = 'Selesai';
        _aktivitasList[aktIdx]['taxRate'] = taxRate;
        _aktivitasList[aktIdx]['taxAmount'] = taxAmount;
        _aktivitasList[aktIdx]['netEarnings'] = netEarnings;
        if ((_aktivitasList[aktIdx]['workerPhone']?.toString().isEmpty ?? true) && workerPhone.isNotEmpty) {
          _aktivitasList[aktIdx]['workerPhone'] = workerPhone;
        }
        if ((_aktivitasList[aktIdx]['workerName']?.toString().isEmpty ?? true) && wName.isNotEmpty && wName != 'Pekerja') {
          _aktivitasList[aktIdx]['workerName'] = wName;
        }
        if (proofPhotoPath != null && proofPhotoPath.isNotEmpty) {
          _aktivitasList[aktIdx]['proofPhotoPath'] = proofPhotoPath;
        }
      }
    });

    // 2. Penyesuaian Saldo untuk Pekerja & Pemberi Kerja
    if (metode == 'Saldo JasaMu' || metode == 'Saldo') {
      // Potong Saldo Pemberi Kerja (Employer) secara penuh
      if (empPhone.isNotEmpty) {
        final currentEmpSaldo = await DbHelper().getUserSaldo(empPhone);
        final updatedEmpSaldo = (currentEmpSaldo - priceInt).clamp(
          0,
          999999999,
        );
        await DbHelper().saveUserSaldo(empPhone, updatedEmpSaldo);
        if (myPhone.isNotEmpty && myPhone == empPhone) {
          setState(() {
            _saldo = updatedEmpSaldo;
          });
        }
      }

      // Tambahkan Saldo ke Pekerja (Worker) setelah potongan pajak aplikasi
      if (workerPhone.isNotEmpty) {
        final currentWorkerSaldo = await DbHelper().getUserSaldo(workerPhone);
        final updatedWorkerSaldo = currentWorkerSaldo + netEarnings;
        await DbHelper().saveUserSaldo(workerPhone, updatedWorkerSaldo);
        if (myPhone.isNotEmpty && myPhone == workerPhone) {
          setState(() {
            _saldo = updatedWorkerSaldo;
          });
        }
      }
    } else {
      // Metode Tunai: Tambahkan hasil pengerjaan tugas ke saldo Pekerja (Worker) setelah potongan pajak aplikasi
      if (workerPhone.isNotEmpty) {
        final currentWorkerSaldo = await DbHelper().getUserSaldo(workerPhone);
        final updatedWorkerSaldo = currentWorkerSaldo + netEarnings;
        await DbHelper().saveUserSaldo(workerPhone, updatedWorkerSaldo);
        if (myPhone.isNotEmpty && myPhone == workerPhone) {
          setState(() {
            _saldo = updatedWorkerSaldo;
          });
        }
      }
    }

    final myName = (_userData['name'] ?? widget.userData['name'] ?? '')
        .toString()
        .trim();
    final empName = (targetTask['client'] ?? '').toString().trim();
    final bool isMyEmployer =
        (myPhone.isNotEmpty && empPhone == myPhone) ||
        (myName.isNotEmpty && empName == myName);

    _saveTasksToDb();

    // Notifikasi dan Dialog Rating (khusus Pemberi Kerja)
    final String taskId = targetTask['id']?.toString() ?? '';
    final String taskTitle = targetTask['title']?.toString() ?? 'Pekerjaan';

    // Kirim notifikasi ke Pemberi Kerja
    if (empPhone.isNotEmpty) {
      await DbHelper().addNotification(
        targetPhone: empPhone,
        title: 'Pekerjaan Selesai!',
        body: 'Pekerjaan "$taskTitle" telah diselesaikan oleh $wName.',
        type: 'selesai',
        taskId: taskId,
      );
    }

    // Kirim notifikasi ke Pekerja dengan rincian upah bersih & potongan pajak
    if (wPhone.isNotEmpty) {
      final String taxInfo = workerHasKtam ? '5% (Spesial KTAM)' : '10% (Mitra Umum)';
      await DbHelper().addNotification(
        targetPhone: wPhone,
        title: 'Pekerjaan Selesai!',
        body:
            'Pekerjaan "$taskTitle" telah selesai. Upah bersih ${_formatRupiah(netEarnings)} (setelah potongan pajak aplikasi $taxInfo ${_formatRupiah(taxAmount)}) telah masuk ke Saldo.',
        type: 'selesai',
        taskId: taskId,
      );
    }

    // Reload notifikasi lokal
    if (myPhone.isNotEmpty) {
      final notifs = await DbHelper().getNotifications(myPhone);
      if (mounted) {
        setState(() {
          _notifikasiList = notifs;
        });
      }
    }

    if (mounted) {
      if (isMyEmployer) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pekerjaan "$taskTitle" telah dikonfirmasi selesai!',
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF16A34A),
            duration: const Duration(seconds: 4),
          ),
        );

        // Hanya tampilkan Dialog Rating jika akun yang login adalah Pemberi Kerja
        if (wPhone.isNotEmpty || wName.isNotEmpty) {
          Future.delayed(const Duration(milliseconds: 600), () {
            if (mounted) {
              RatingDialog.show(
                context,
                taskId: taskId,
                taskTitle: taskTitle,
                workerName: wName,
                workerPhone: wPhone,
                onRatingSubmitted: () {
                  setState(() {
                    _profilRefreshTrigger++;
                  });
                },
              );
            }
          });
        }
      } else {
        setState(() {
          _profilRefreshTrigger++;
        });
        final String taxInfo = workerHasKtam ? '5% (KTAM)' : '10% (Umum)';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pekerjaan "$taskTitle" selesai! Upah bersih ${_formatRupiah(netEarnings)} (setelah pajak $taxInfo ${_formatRupiah(taxAmount)}) telah masuk ke Saldo.',
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF16A34A),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  void _onFabPressed() {
    // FAB hanya berfungsi saat mode Pemberi Kerja
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            FormulirJasaPage(saldo: _saldo, onTaskAdded: _addTugas),
      ),
    );
  }

  List<Widget> get _pages => [
    _isMitraMode
        ? BerandaPemberiKerjaPage(
            userData: _userData,
            tugasList: _tugasList,
            saldo: _saldo,
            onDeleteTugas: _deleteTugas,
            onEditTugas: _editTugas,
            onSelesaikanTugas: _selesaikanPekerjaan,
            notifikasiList: _notifikasiList,
            onMarkNotifRead: _onMarkNotifRead,
            onClearNotif: _onClearNotif,
            onLogout: _onLogout,
            onRefreshTasks: _loadPersistedTasks,
          )
        : BerandaPage(
            userData: _userData,
            tugasList: _tugasList,
            saldo: _saldo,
            onAmbilPekerjaan: _ambilPekerjaan,
            notifikasiList: _notifikasiList,
            onMarkNotifRead: _onMarkNotifRead,
            onClearNotif: _onClearNotif,
            onLogout: _onLogout,
          ),
    AktifitasPage(
      userData: _userData,
      aktivitasList: _aktivitasList,
      saldo: _saldo,
      onSelesaikan: (idx, {String? proofPhotoPath}) =>
          _selesaikanPekerjaan(idx, proofPhotoPath: proofPhotoPath),
      onHapusTugas: _deleteTugas,
      onBatalTugasPekerja: _batalTugasPekerja,
      onRatingSubmitted: () {
        setState(() {
          _profilRefreshTrigger++;
        });
      },
    ),
    ChatListPage(userData: widget.userData),
    ProfilPage(
      userData: _userData,
      isMitraMode: _isMitraMode,
      onToggleMode: _toggleMode,
      saldo: _saldo,
      onUserUpdated: _onUserUpdated,
      refreshTrigger: _profilRefreshTrigger,
    ),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 3) {
        _profilRefreshTrigger++;
      }
    });
    if (index == 0) {
      _loadPersistedTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingTasks) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF2563EB)),
        ),
      );
    }
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      // FAB hanya tampil saat mode Pemberi Kerja
      floatingActionButton: _isMitraMode
          ? FloatingActionButton(
              heroTag: 'main_fab',
              onPressed: _onFabPressed,
              backgroundColor: const Color(0xFFEA580C),
              shape: const CircleBorder(),
              elevation: 4,
              child: const Icon(
                Icons.add_rounded,
                color: Colors.white,
                size: 30,
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0F172A).withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomAppBar(
          elevation: 0,
          color: Colors.white,
          padding: EdgeInsets.zero,
          height: 72,
          shape: _isMitraMode ? const CircularNotchedRectangle() : null,
          notchMargin: 8.0,
          child: Row(
            children: _isMitraMode
                ? [
                    Expanded(
                      child: _buildNavItem(
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home_rounded,
                        label: 'Beranda',
                        index: 0,
                      ),
                    ),
                    Expanded(
                      child: _buildNavItem(
                        icon: Icons.receipt_long_outlined,
                        activeIcon: Icons.receipt_long_rounded,
                        label: 'Aktifitas',
                        index: 1,
                      ),
                    ),
                    const SizedBox(width: 24),
                    Expanded(
                      child: _buildNavItem(
                        icon: Icons.chat_bubble_outline_rounded,
                        activeIcon: Icons.chat_bubble_rounded,
                        label: 'Chat',
                        index: 2,
                      ),
                    ),
                    Expanded(
                      child: _buildNavItem(
                        icon: Icons.person_outline_rounded,
                        activeIcon: Icons.person_rounded,
                        label: 'Saya',
                        index: 3,
                      ),
                    ),
                  ]
                : [
                    Expanded(
                      child: _buildNavItem(
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home_rounded,
                        label: 'Beranda',
                        index: 0,
                      ),
                    ),
                    Expanded(
                      child: _buildNavItem(
                        icon: Icons.receipt_long_outlined,
                        activeIcon: Icons.receipt_long_rounded,
                        label: 'Aktifitas',
                        index: 1,
                      ),
                    ),
                    Expanded(
                      child: _buildNavItem(
                        icon: Icons.chat_bubble_outline_rounded,
                        activeIcon: Icons.chat_bubble_rounded,
                        label: 'Chat',
                        index: 2,
                      ),
                    ),
                    Expanded(
                      child: _buildNavItem(
                        icon: Icons.person_outline_rounded,
                        activeIcon: Icons.person_rounded,
                        label: 'Saya',
                        index: 3,
                      ),
                    ),
                  ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;
    return InkWell(
      onTap: () => _onItemTapped(index),
      borderRadius: BorderRadius.circular(16),
      child: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: isSelected
              ? BoxDecoration(
                  color: _activeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                )
              : null,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isSelected ? activeIcon : icon,
                  color: isSelected ? _activeColor : const Color(0xFF94A3B8),
                  size: 22,
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isSelected ? _activeColor : const Color(0xFF64748B),
                    fontSize: 10.5,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
