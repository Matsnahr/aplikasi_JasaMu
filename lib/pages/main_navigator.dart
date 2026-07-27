import 'package:flutter/material.dart';
import 'beranda_page.dart';
import 'beranda_pemberi_kerja_page.dart';
import 'aktifitas_page.dart';
import 'chat_list_page.dart';
import 'profil_page.dart';
import 'formulir_jasa_page.dart';
import '../widgets/rating_dialog.dart';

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

  Future<void> _loadPersistedTasks() async {
    try {
      final phone = _userData['phone']?.toString() ?? widget.userData['phone']?.toString() ?? '';
      final name = _userData['name']?.toString() ?? widget.userData['name']?.toString() ?? '';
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
          _aktivitasList = tasks.where((t) {
            final tWorkerPhone = DbHelper.normalizePhone(t['workerPhone']?.toString() ?? '');
            final tEmployerPhone = DbHelper.normalizePhone(t['employerPhone']?.toString() ?? '');
            final tWorkerName = (t['workerName'] ?? '').toString().trim();
            final tClient = (t['client'] ?? '').toString().trim();

            final isWorker = (normPhone.isNotEmpty && tWorkerPhone == normPhone) ||
                             (name.isNotEmpty && tWorkerName == name);
            final isClient = (normPhone.isNotEmpty && tEmployerPhone == normPhone) ||
                             (name.isNotEmpty && tClient == name);
            final hasActiveStatus = t['status'] == 'Sedang dikerjakan' ||
                                    t['status'] == 'Proses' ||
                                    t['status'] == 'Selesai';
            return (isWorker || isClient) && hasActiveStatus;
          }).map((t) {
            final map = Map<String, dynamic>.from(t);
            if (map['status'] == 'Sedang dikerjakan') map['status'] = 'Proses';
            return map;
          }).toList();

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
    final phone = _userData['phone']?.toString() ?? widget.userData['phone']?.toString() ?? '';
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
    final phone = _userData['phone']?.toString() ?? widget.userData['phone']?.toString() ?? '';
    setState(() {
      _notifikasiList.clear();
    });
    if (phone.isNotEmpty) {
      await DbHelper().saveNotifications(phone, []);
    }
  }

  Future<void> _saveTasksToDb() async {
    await DbHelper().saveTasks(_tugasList);
    final phone = _userData['phone']?.toString() ?? widget.userData['phone']?.toString();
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
      newTugas['client'] = _userData['name'] ?? widget.userData['name'] ?? 'Pemberi Kerja';
      newTugas['employerPhone'] = _userData['phone'] ?? widget.userData['phone'] ?? '';
      newTugas['status'] = 'Menunggu pekerja';
      newTugas['isWaiting'] = true;
      _tugasList.insert(0, newTugas);
    });
    _saveTasksToDb();
  }

  void _deleteTugas(int index) {
    setState(() {
      if (index >= 0 && index < _tugasList.length) {
        String? id = _tugasList[index]['id'];
        _tugasList.removeAt(index);
        if (id != null) {
          _aktivitasList.removeWhere((a) => a['id'] == id);
        }
      }
    });
    _saveTasksToDb();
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
    final String workerName = _userData['name'] ?? widget.userData['name'] ?? 'Pekerja';
    final String workerPhone = _userData['phone'] ?? widget.userData['phone'] ?? '';
    final String employerPhone = tugas['employerPhone']?.toString() ?? '';
    final String taskTitle = tugas['title']?.toString() ?? 'Pekerjaan';
    final String taskId = tugas['id']?.toString() ?? '';

    setState(() {
      int index = _tugasList.indexWhere((t) =>
        (taskId.isNotEmpty && t['id'] == taskId) ||
        (t['title'] == tugas['title'] && t['time'] == tugas['time'])
      );

      if (index != -1) {
        _tugasList[index]['status'] = 'Sedang dikerjakan';
        _tugasList[index]['isWaiting'] = false;
        _tugasList[index]['workerName'] = workerName;
        _tugasList[index]['workerPhone'] = workerPhone;

        final activeTask = Map<String, dynamic>.from(_tugasList[index]);
        activeTask['status'] = 'Proses';

        int aktIndex = _aktivitasList.indexWhere((a) =>
          (taskId.isNotEmpty && a['id'] == taskId) ||
          (a['title'] == tugas['title'] && a['time'] == tugas['time'])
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
        body: 'Pekerjaan "$taskTitle" saat ini sedang dalam proses pengerjaan oleh $workerName.',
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
        body: 'Pekerjaan "$taskTitle" sedang dalam proses pengerjaan. Silakan selesaikan tepat waktu.',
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

  void _selesaikanPekerjaan(dynamic taskIdentifier, {String? proofPhotoPath}) async {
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
        tugasIdx = _tugasList.indexWhere((t) => t['id'] == targetTask?['id'] || (t['title'] == targetTask?['title'] && t['time'] == targetTask?['time']));
      }
    } else if (taskIdentifier is Map) {
      targetTask = Map<String, dynamic>.from(taskIdentifier);
      String id = targetTask['id'] ?? '';
      tugasIdx = _tugasList.indexWhere((t) => (id.isNotEmpty && t['id'] == id) || (t['title'] == targetTask?['title'] && t['time'] == targetTask?['time']));
      aktIdx = _aktivitasList.indexWhere((a) => (id.isNotEmpty && a['id'] == id) || (a['title'] == targetTask?['title'] && a['time'] == targetTask?['time']));
    }

    if (targetTask == null) return;

    final String metode = targetTask['metodePembayaran']?.toString() ?? targetTask['metode']?.toString() ?? 'Tunai';
    final String priceStr = (targetTask['price'] ?? '0').toString().replaceAll(RegExp(r'[^0-9]'), '');
    final int priceInt = int.tryParse(priceStr) ?? 0;

    final myPhone = DbHelper.normalizePhone(_userData['phone']?.toString() ?? widget.userData['phone']?.toString() ?? '');
    final empPhone = DbHelper.normalizePhone(targetTask['employerPhone']?.toString() ?? '');
    final workerPhone = DbHelper.normalizePhone(targetTask['workerPhone']?.toString() ?? '');

    // 1. Update status tugas & simpan foto bukti ke task data
    setState(() {
      if (tugasIdx != -1) {
        _tugasList[tugasIdx]['status'] = 'Selesai';
        _tugasList[tugasIdx]['isWaiting'] = false;
        if (proofPhotoPath != null && proofPhotoPath.isNotEmpty) {
          _tugasList[tugasIdx]['proofPhotoPath'] = proofPhotoPath;
        }
      }
      if (aktIdx != -1) {
        _aktivitasList[aktIdx]['status'] = 'Selesai';
        if (proofPhotoPath != null && proofPhotoPath.isNotEmpty) {
          _aktivitasList[aktIdx]['proofPhotoPath'] = proofPhotoPath;
        }
      }
    });

    // 2. Penyesuaian Saldo untuk Pekerja & Pemberi Kerja
    if (metode == 'Saldo JasaMu' || metode == 'Saldo') {
      // Potong Saldo Pemberi Kerja (Employer)
      if (empPhone.isNotEmpty) {
        final currentEmpSaldo = await DbHelper().getUserSaldo(empPhone);
        final updatedEmpSaldo = (currentEmpSaldo - priceInt).clamp(0, 999999999);
        await DbHelper().saveUserSaldo(empPhone, updatedEmpSaldo);
        if (myPhone.isNotEmpty && myPhone == empPhone) {
          setState(() {
            _saldo = updatedEmpSaldo;
          });
        }
      }

      // Tambahkan Saldo ke Pekerja (Worker)
      if (workerPhone.isNotEmpty) {
        final currentWorkerSaldo = await DbHelper().getUserSaldo(workerPhone);
        final updatedWorkerSaldo = currentWorkerSaldo + priceInt;
        await DbHelper().saveUserSaldo(workerPhone, updatedWorkerSaldo);
        if (myPhone.isNotEmpty && myPhone == workerPhone) {
          setState(() {
            _saldo = updatedWorkerSaldo;
          });
        }
      }
    } else {
      // Metode Tunai: Tambahkan hasil pengerjaan tugas ke saldo Pekerja (Worker)
      if (workerPhone.isNotEmpty) {
        final currentWorkerSaldo = await DbHelper().getUserSaldo(workerPhone);
        final updatedWorkerSaldo = currentWorkerSaldo + priceInt;
        await DbHelper().saveUserSaldo(workerPhone, updatedWorkerSaldo);
        if (myPhone.isNotEmpty && myPhone == workerPhone) {
          setState(() {
            _saldo = updatedWorkerSaldo;
          });
        }
      }
    }

    final myName = (_userData['name'] ?? widget.userData['name'] ?? '').toString().trim();
    final empName = (targetTask['client'] ?? '').toString().trim();
    final bool isMyEmployer = (myPhone.isNotEmpty && empPhone == myPhone) || (myName.isNotEmpty && empName == myName);

    _saveTasksToDb();

    // Notifikasi dan Dialog Rating (khusus Pemberi Kerja)
    final String taskId = targetTask['id']?.toString() ?? '';
    final String taskTitle = targetTask['title']?.toString() ?? 'Pekerjaan';
    final String wName = targetTask['workerName']?.toString() ?? 'Pekerja';
    final String wPhone = targetTask['workerPhone']?.toString() ?? '';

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

    // Kirim notifikasi ke Pekerja
    if (wPhone.isNotEmpty) {
      await DbHelper().addNotification(
        targetPhone: wPhone,
        title: 'Pekerjaan Selesai!',
        body: 'Pekerjaan "$taskTitle" telah dikonfirmasi selesai. Upah/Saldo telah ditambahkan.',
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
                  setState(() {});
                },
              );
            }
          });
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Pekerjaan "$taskTitle" berhasil diselesaikan! Upah/Saldo telah ditambahkan.',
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
        builder: (context) => FormulirJasaPage(
          saldo: _saldo,
          onTaskAdded: _addTugas,
        ),
      ),
    );
  }

  List<Widget> get _pages => [
    _isMitraMode
        ? BerandaPemberiKerjaPage(
            userData: widget.userData,
            tugasList: _tugasList,
            saldo: _saldo,
            onDeleteTugas: _deleteTugas,
            onEditTugas: _editTugas,
            onSelesaikanTugas: _selesaikanPekerjaan,
            notifikasiList: _notifikasiList,
            onMarkNotifRead: _onMarkNotifRead,
            onClearNotif: _onClearNotif,
          )
        : BerandaPage(
            userData: widget.userData,
            tugasList: _tugasList,
            saldo: _saldo,
            onAmbilPekerjaan: _ambilPekerjaan,
            notifikasiList: _notifikasiList,
            onMarkNotifRead: _onMarkNotifRead,
            onClearNotif: _onClearNotif,
          ),
    AktifitasPage(
      userData: widget.userData,
      aktivitasList: _aktivitasList,
      saldo: _saldo,
      onSelesaikan: (idx, {String? proofPhotoPath}) =>
          _selesaikanPekerjaan(idx, proofPhotoPath: proofPhotoPath),
    ),
    ChatListPage(userData: widget.userData),
    ProfilPage(
      userData: _userData,
      isMitraMode: _isMitraMode,
      onToggleMode: _toggleMode,
      saldo: _saldo,
      onUserUpdated: _onUserUpdated,
    ),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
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
              child: const Icon(Icons.add, color: Colors.white, size: 32),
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
          shape: _isMitraMode ? const CircularNotchedRectangle() : null,
          notchMargin: 8.0,
          child: SizedBox(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                Row(
                  children: [
                    _buildNavItem(
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home_rounded,
                      label: 'Beranda',
                      index: 0,
                    ),
                    _buildNavItem(
                      icon: Icons.receipt_long_outlined,
                      activeIcon: Icons.receipt_long_rounded,
                      label: 'Aktifitas',
                      index: 1,
                    ),
                  ],
                ),
                Row(
                  children: [
                    _buildNavItem(
                      icon: Icons.chat_bubble_outline_rounded,
                      activeIcon: Icons.chat_bubble_rounded,
                      label: 'Chat',
                      index: 2,
                    ),
                    _buildNavItem(
                      icon: Icons.person_outline_rounded,
                      activeIcon: Icons.person_rounded,
                      label: 'Saya',
                      index: 3,
                    ),
                  ],
                ),
              ],
            ),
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: isSelected
              ? BoxDecoration(
                  color: _activeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                color: isSelected ? _activeColor : const Color(0xFF94A3B8),
                size: 22,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? _activeColor : const Color(0xFF64748B),
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
