import 'package:flutter/material.dart';
import 'temukan_pekerjaan_page.dart';
import 'notifikasi_page.dart';
import '../widgets/job_card.dart';
import '../database/db_helper.dart';

class BerandaPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final List<Map<String, dynamic>> tugasList;
  final int saldo;
  final Function(Map<String, dynamic>) onAmbilPekerjaan;
  final List<Map<String, dynamic>> notifikasiList;
  final Function(int) onMarkNotifRead;
  final VoidCallback onClearNotif;

  const BerandaPage({
    super.key,
    required this.userData,
    required this.tugasList,
    required this.saldo,
    required this.onAmbilPekerjaan,
    this.notifikasiList = const [],
    required this.onMarkNotifRead,
    required this.onClearNotif,
  });

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  String _selectedCategory = 'Semua';

  final List<Map<String, dynamic>> _kategoriList = [
    {'name': 'Semua', 'icon': Icons.grid_view_rounded},
    {'name': 'Kebersihan & Kerapian', 'icon': Icons.cleaning_services_rounded},
    {'name': 'Bantuan Tenaga & Angkut', 'icon': Icons.local_shipping_rounded},
    {'name': 'Kurir, Titip Beli & Antrean', 'icon': Icons.directions_run_rounded},
    {'name': 'Tukang & Perbaikan Ringan', 'icon': Icons.home_repair_service_rounded},
    {'name': 'Halaman & Lingkungan Luar', 'icon': Icons.park_rounded},
    {'name': 'Bantuan Digital & Elektronik Ringan', 'icon': Icons.devices_rounded},
    {'name': 'Pekerjaan Serabutan & Acara', 'icon': Icons.event_available_rounded},
    {'name': 'Lainnya', 'icon': Icons.more_horiz_rounded},
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderSection(context),
          const SizedBox(height: 24),

          // Kategori Quick Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Kategori Jasa',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => TemukanPekerjaanPage(
                              tugasList: widget.tugasList,
                              onAmbilPekerjaan: widget.onAmbilPekerjaan,
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'Lihat Semua',
                        style: TextStyle(
                          color: Color(0xFF2563EB),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _kategoriList.length,
                    itemBuilder: (context, index) {
                      final kat = _kategoriList[index];
                      final bool isSelected = _selectedCategory == kat['name'];

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = kat['name'];
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? const LinearGradient(
                                    colors: [Color(0xFF1E40AF), Color(0xFF2563EB)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isSelected ? null : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? Colors.transparent : const Color(0xFFE2E8F0),
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF2563EB).withValues(alpha: 0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : [
                                    BoxShadow(
                                      color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                kat['icon'] as IconData,
                                size: 16,
                                color: isSelected ? Colors.white : const Color(0xFF64748B),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                kat['name'],
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                                  color: isSelected ? Colors.white : const Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Daftar Tugas "Sedang Dibutuhkan"
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pekerjaan Terbaru',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 14),
                Builder(builder: (context) {
                  final userPhone = widget.userData['phone']?.toString() ?? '';
                  final userName = widget.userData['name']?.toString() ?? '';
                  final normUserPhone = DbHelper.normalizePhone(userPhone);

                  final availableTasks = widget.tugasList.where((t) {
                    if (t['isWaiting'] != true) return false;

                    // Filter kategori
                    if (_selectedCategory != 'Semua') {
                      final tKat = (t['kategori'] ?? '').toString().toLowerCase();
                      final selKat = _selectedCategory.toLowerCase();
                      if (!tKat.contains(selKat) && !selKat.contains(tKat)) {
                        return false;
                      }
                    }

                    // Jangan tampilkan tugas milik sendiri
                    final tEmployerPhone = DbHelper.normalizePhone(t['employerPhone']?.toString() ?? '');
                    final tClient = (t['client'] ?? '').toString().trim();
                    if (normUserPhone.isNotEmpty && tEmployerPhone == normUserPhone) return false;
                    if (userName.isNotEmpty && tClient == userName) return false;
                    return true;
                  }).toList();

                  if (availableTasks.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: Color(0xFFEFF6FF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.work_off_outlined, color: Color(0xFF2563EB), size: 36),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Belum Ada Pekerjaan',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Belum ada tugas yang diposting untuk kategori ini.',
                            style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: availableTasks.map((tugas) {
                      return buildJobCard(
                        context,
                        tugas,
                        () => widget.onAmbilPekerjaan(tugas),
                        currentUserData: widget.userData,
                      );
                    }).toList(),
                  );
                }),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context) {
    final String name = widget.userData['name'] ?? 'Pengguna';
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : 'P';
    final int unreadCount = widget.notifikasiList.where((n) => n['isRead'] != true).length;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Gradient header background
        Container(
          height: 220,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0F172A), Color(0xFF1E40AF), Color(0xFF2563EB)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          padding: const EdgeInsets.only(
            top: 56,
            left: 20,
            right: 20,
            bottom: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.waving_hand_rounded, color: Color(0xFFFBBF24), size: 14),
                          SizedBox(width: 6),
                          Text(
                            'Halo, Selamat Datang',
                            style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // Bell notification icon
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NotifikasiPage(
                                notifikasiList: widget.notifikasiList,
                                onClearAll: widget.onClearNotif,
                                onMarkRead: widget.onMarkNotifRead,
                              ),
                            ),
                          );
                        },
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  width: 1.5,
                                ),
                              ),
                              child: const Icon(
                                Icons.notifications_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                            if (unreadCount > 0)
                              Positioned(
                                top: -3,
                                right: -3,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF97316),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 1.5),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFFF97316).withValues(alpha: 0.5),
                                        blurRadius: 6,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  constraints: const BoxConstraints(
                                    minWidth: 18,
                                    minHeight: 18,
                                  ),
                                  child: Text(
                                    unreadCount > 9 ? '9+' : '$unreadCount',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Avatar
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 10, offset: const Offset(0, 4)),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 22,
                          backgroundColor: Colors.white,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: Color(0xFF1E40AF),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Search bar
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TemukanPekerjaanPage(
                        tugasList: widget.tugasList,
                        onAmbilPekerjaan: widget.onAmbilPekerjaan,
                      ),
                    ),
                  );
                },
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(23),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: const [
                      SizedBox(width: 16),
                      Icon(Icons.search_rounded, color: Color(0xFF2563EB), size: 20),
                      SizedBox(width: 10),
                      Text(
                        'Cari pekerjaan atau keahlian...',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Card Saldo (overlap bawah header)
        Positioned(
          top: 190,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.account_balance_wallet_rounded, size: 18, color: Color(0xFF2563EB)),
                        SizedBox(width: 8),
                        Text(
                          'Dompet JasaMu',
                          style: TextStyle(color: Color(0xFF475569), fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.verified_rounded, size: 12, color: Color(0xFF16A34A)),
                          SizedBox(width: 4),
                          Text(
                            'Verified',
                            style: TextStyle(color: Color(0xFF16A34A), fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  formatRupiah(widget.saldo),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 18),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildIconAction(Icons.add_circle_outline_rounded, 'Isi Saldo'),
                    _buildIconAction(Icons.arrow_downward_rounded, 'Minta'),
                    _buildIconAction(Icons.send_rounded, 'Kirim'),
                    _buildIconAction(Icons.account_balance_rounded, 'Tarik Tunai'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 360),
      ],
    );
  }

  Widget _buildIconAction(IconData icon, String label) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fitur $label akan segera hadir!'),
            duration: const Duration(seconds: 1),
            backgroundColor: const Color(0xFF2563EB),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: const Color(0xFF2563EB), size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
          ),
        ],
      ),
    );
  }
}
