import 'package:flutter/material.dart';
import 'beranda_page.dart';
import 'beranda_pemberi_kerja_page.dart';
import 'aktifitas_page.dart';
import 'chat_list_page.dart';
import 'profil_page.dart';
import 'formulir_jasa_page.dart';

class MainNavigator extends StatefulWidget {
  final Map<String, dynamic> userData;
  const MainNavigator({super.key, required this.userData});

  @override
  State<MainNavigator> createState() => _MainNavigatorState();
}

class _MainNavigatorState extends State<MainNavigator> {
  int _selectedIndex = 0;
  bool _isMitraMode = false;

  // Daftar tugas aktif yang dikelola oleh MainNavigator (shared state)
  final List<Map<String, dynamic>> _tugasList = [
    {
      'title': 'Antar Barang',
      'time': '08.00',
      'client': 'Aarka Jersy',
      'price': 'Rp 40.000',
      'status': 'Menunggu pekerja',
      'isWaiting': true,
      'detail': 'Antar barang ke lokasi tujuan.',
      'lokasiAwal': 'Aarka Jersy',
      'lokasiTujuan': 'Mertoyudan, Magelang',
      'tanggal': '08/01/2026',
      'jam': '08.00',
    },
    {
      'title': 'Bersih Rumah',
      'time': '06.37',
      'client': 'Perumahan Kalideres',
      'price': 'Rp 70.000',
      'status': 'Sedang dikerjakan',
      'isWaiting': false,
      'detail': 'Bersih-bersih seluruh ruangan rumah 3 kamar.',
      'lokasiAwal': 'Rumah Sendiri',
      'lokasiTujuan': 'Perumahan Kalideres',
      'tanggal': '07/01/2026',
      'jam': '06.37',
    },
  ];

  final List<Map<String, dynamic>> _aktivitasList = [];
  int _saldo = 300000;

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
      _tugasList.insert(0, tugas);
    });
  }

  void _deleteTugas(int index) {
    setState(() {
      _tugasList.removeAt(index);
    });
  }

  void _editTugas(int index, Map<String, dynamic> updatedTugas) {
    setState(() {
      _tugasList[index] = updatedTugas;
    });
  }

  void _ambilPekerjaan(Map<String, dynamic> tugas) {
    setState(() {
      int index = _tugasList.indexWhere((t) => t['title'] == tugas['title'] && t['time'] == tugas['time']);
      if (index != -1) {
        _tugasList[index]['status'] = 'Sedang dikerjakan';
        _tugasList[index]['isWaiting'] = false;
      }
      _aktivitasList.insert(0, Map.from(tugas)..['status'] = 'Proses');
    });
  }

  void _selesaikanPekerjaan(int index) {
    setState(() {
      _aktivitasList[index]['status'] = 'Selesai';
      String priceStr = _aktivitasList[index]['price'].toString().replaceAll(RegExp(r'[^0-9]'), '');
      _saldo += int.tryParse(priceStr) ?? 0;
    });
  }

  void _onFabPressed() {
    // FAB hanya berfungsi saat mode Pemberi Kerja
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            FormulirJasaPage(onTaskAdded: _addTugas), // Panggil _addTugas
      ),
    );
  }

  List<Widget> get _pages => [
    _isMitraMode
        ? BerandaPemberiKerjaPage(
            userData: widget.userData,
            tugasList: _tugasList,
            onDeleteTugas: _deleteTugas,
            onEditTugas: _editTugas,
          )
        : BerandaPage(
            userData: widget.userData,
            tugasList: _tugasList,
            saldo: _saldo,
            onAmbilPekerjaan: _ambilPekerjaan,
          ),
    AktifitasPage(
      aktivitasList: _aktivitasList,
      saldo: _saldo,
      onSelesaikan: _selesaikanPekerjaan,
    ),
    const ChatListPage(),
    ProfilPage(
      userData: widget.userData,
      isMitraMode: _isMitraMode,
      onToggleMode: _toggleMode,
      saldo: _saldo,
    ),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      // FAB hanya tampil saat mode Pemberi Kerja
      floatingActionButton: _isMitraMode
          ? FloatingActionButton(
              onPressed: _onFabPressed,
              backgroundColor: const Color(0xFFEA580C),
              shape: const CircleBorder(),
              elevation: 4,
              child: const Icon(Icons.add, color: Colors.white, size: 32),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: _isMitraMode ? const CircularNotchedRectangle() : null,
        notchMargin: 8.0,
        color: Colors.white,
        elevation: 8,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Row(
                children: [
                  _buildNavItem(
                    icon: Icons.home_outlined,
                    label: 'Beranda',
                    index: 0,
                  ),
                  _buildNavItem(
                    icon: Icons.receipt_long_outlined,
                    label: 'Aktifitas',
                    index: 1,
                  ),
                ],
              ),
              Row(
                children: [
                  _buildNavItem(
                    icon: Icons.chat_bubble_outline,
                    label: 'Chat',
                    index: 2,
                  ),
                  _buildNavItem(
                    icon: Icons.person_outline,
                    label: 'Saya',
                    index: 3,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;
    return MaterialButton(
      minWidth: 80,
      onPressed: () => _onItemTapped(index),
      splashColor: _activeColor.withValues(alpha: 0.1),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: isSelected ? _activeColor : Colors.grey),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? _activeColor : Colors.grey,
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
