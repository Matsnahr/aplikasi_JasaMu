import 'package:flutter/material.dart';
import 'beranda_page.dart';
import 'beranda_pemberi_kerja_page.dart';
import 'aktifitas_page.dart';
import 'chat_list_page.dart';
import 'profil_page.dart';
import 'formulir_jasa_page.dart';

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
  int _saldo = 300000;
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
      final phone = widget.userData['phone']?.toString() ?? '';
      final name = widget.userData['name']?.toString() ?? '';
      final normPhone = DbHelper.normalizePhone(phone);
      final tasks = await DbHelper().getTasks();
      final userSaldo = await DbHelper().getUserSaldo(phone);

      if (mounted) {
        setState(() {
          _saldo = userSaldo;
          _tugasList = tasks;

          // Filter aktivitas khusus akun ini (baik sebagai pekerja maupun pemberi kerja)
          // Menggunakan normalizePhone untuk konsistensi perbandingan nomor HP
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

  Future<void> _saveTasksToDb() async {
    await DbHelper().saveTasks(_tugasList);
    final phone = widget.userData['phone']?.toString();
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
      newTugas['client'] = widget.userData['name'] ?? 'Pemberi Kerja';
      newTugas['employerPhone'] = widget.userData['phone'] ?? '';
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

  void _ambilPekerjaan(Map<String, dynamic> tugas) {
    setState(() {
      String taskId = tugas['id'] ?? '';
      int index = _tugasList.indexWhere((t) =>
        (taskId.isNotEmpty && t['id'] == taskId) ||
        (t['title'] == tugas['title'] && t['time'] == tugas['time'])
      );

      if (index != -1) {
        _tugasList[index]['status'] = 'Sedang dikerjakan';
        _tugasList[index]['isWaiting'] = false;
        _tugasList[index]['workerName'] = widget.userData['name'] ?? 'Pekerja';
        _tugasList[index]['workerPhone'] = widget.userData['phone'] ?? '';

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
  }

  void _selesaikanPekerjaan(dynamic taskIdentifier) async {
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

    final String metode = targetTask?['metodePembayaran']?.toString() ?? targetTask?['metode']?.toString() ?? 'Tunai';
    final String priceStr = (targetTask?['price'] ?? '0').toString().replaceAll(RegExp(r'[^0-9]'), '');
    final int priceInt = int.tryParse(priceStr) ?? 0;

    final myPhone = DbHelper.normalizePhone(widget.userData['phone']?.toString() ?? '');
    final myName = (widget.userData['name'] ?? '').toString().trim();
    final empPhone = DbHelper.normalizePhone(targetTask?['employerPhone']?.toString() ?? '');
    final empName = (targetTask?['client'] ?? '').toString().trim();

    final bool isMyEmployer = (myPhone.isNotEmpty && empPhone == myPhone) || (myName.isNotEmpty && empName == myName);

    setState(() {
      if (tugasIdx != -1) {
        _tugasList[tugasIdx]['status'] = 'Selesai';
        _tugasList[tugasIdx]['isWaiting'] = false;
      }
      if (aktIdx != -1) {
        _aktivitasList[aktIdx]['status'] = 'Selesai';
      }

      if (metode == 'Saldo JasaMu' || metode == 'Saldo') {
        // Jika user saat ini adalah Pemberi Kerja: potong saldonya
        if (isMyEmployer) {
          _saldo = (_saldo - priceInt).clamp(0, 999999999);
        } else {
          // Jika user saat ini adalah Pekerja: tambah saldonya dari transfer saldo
          _saldo += priceInt;
        }
      } else {
        // Jika metode Tunai (Cash), pembayaran dilakukan tunai di tempat.
        // Jika user adalah pekerja, uang tunai diterima fisik (atau tidak memotong saldo e-wallet).
      }
    });

    // Jika metode Saldo dan Pemberi Kerja adalah user lain di database, kurangi saldo user tersebut di DB
    if ((metode == 'Saldo JasaMu' || metode == 'Saldo') && !isMyEmployer && empPhone.isNotEmpty) {
      final empSaldo = await DbHelper().getUserSaldo(empPhone);
      final newEmpSaldo = (empSaldo - priceInt).clamp(0, 999999999);
      await DbHelper().saveUserSaldo(empPhone, newEmpSaldo);
    }

    _saveTasksToDb();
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
          )
        : BerandaPage(
            userData: widget.userData,
            tugasList: _tugasList,
            saldo: _saldo,
            onAmbilPekerjaan: _ambilPekerjaan,
          ),
    AktifitasPage(
      userData: widget.userData,
      aktivitasList: _aktivitasList,
      saldo: _saldo,
      onSelesaikan: _selesaikanPekerjaan,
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
