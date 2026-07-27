import 'package:flutter/material.dart';
import 'detail_tugas_aktif_page.dart';
import 'notifikasi_page.dart';
import '../database/db_helper.dart';

class BerandaPemberiKerjaPage extends StatelessWidget {
  final Map<String, dynamic> userData;
  final List<Map<String, dynamic>> tugasList;
  final int saldo;
  final Function(int) onDeleteTugas;
  final Function(int, Map<String, dynamic>) onEditTugas;
  final Function(dynamic)? onSelesaikanTugas;
  final List<Map<String, dynamic>> notifikasiList;
  final Function(int) onMarkNotifRead;
  final VoidCallback onClearNotif;

  const BerandaPemberiKerjaPage({
    super.key,
    required this.userData,
    required this.tugasList,
    this.saldo = 0,
    required this.onDeleteTugas,
    required this.onEditTugas,
    this.onSelesaikanTugas,
    this.notifikasiList = const [],
    required this.onMarkNotifRead,
    required this.onClearNotif,
  });

  static const Color _orange = Color(0xFFEA580C);
  static const Color _orangeDark = Color(0xFF7C2D12);

  @override
  Widget build(BuildContext context) {
    final String name = userData['name'] ?? 'Pemberi Kerja';

    final myTasks = tugasList.where((t) {
      final userPhone = DbHelper.normalizePhone(userData['phone']?.toString() ?? '');
      final userName = (userData['name'] ?? '').toString().trim();
      final tEmployerPhone = DbHelper.normalizePhone(t['employerPhone']?.toString() ?? '');
      final tClient = (t['client'] ?? '').toString().trim();

      if (userPhone.isNotEmpty && tEmployerPhone.isNotEmpty) {
        return tEmployerPhone == userPhone;
      }
      return tClient == userName;
    }).toList();

    final waitingCount = myTasks.where((t) => t['isWaiting'] == true || t['status'] == 'Menunggu pekerja').length;
    final processCount = myTasks.where((t) => t['status'] == 'Sedang dikerjakan' || t['status'] == 'Proses').length;
    final doneCount = myTasks.where((t) => t['status'] == 'Selesai').length;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderSection(context, name),
          const SizedBox(height: 24),

          // Dashboard Stats Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                _buildStatTile('Menunggu', '$waitingCount', Icons.hourglass_top_rounded, const Color(0xFFEA580C), const Color(0xFFFFF7ED)),
                const SizedBox(width: 10),
                _buildStatTile('Proses', '$processCount', Icons.bolt_rounded, const Color(0xFF2563EB), const Color(0xFFEFF6FF)),
                const SizedBox(width: 10),
                _buildStatTile('Selesai', '$doneCount', Icons.check_circle_rounded, const Color(0xFF16A34A), const Color(0xFFF0FDF4)),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Section Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tugas Saya',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFED7AA)),
                      ),
                      child: Text(
                        '${myTasks.length} tugas',
                        style: const TextStyle(color: _orange, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                if (myTasks.isEmpty)
                  _buildEmptyState()
                else ...[
                  ...myTasks.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final tugas = entry.value;
                    return _buildTugasCard(context, tugas, idx);
                  }),
                ],
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatTile(String label, String value, IconData icon, Color color, Color bg) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF1F5F9)),
          boxShadow: [
            BoxShadow(color: const Color(0xFF0F172A).withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 3)),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection(BuildContext context, String name) {
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : 'P';
    final int unreadCount = notifikasiList.where((n) => n['isRead'] != true).length;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 200,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_orangeDark, _orange, Color(0xFFF97316)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          padding: const EdgeInsets.only(top: 56, left: 20, right: 20, bottom: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Dashboard Pemberi Kerja', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text(name, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.stars_rounded, color: Colors.white, size: 13),
                        SizedBox(width: 4),
                        Text('Akun Pemberi Kerja', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ],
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
                            notifikasiList: notifikasiList,
                            onClearAll: onClearNotif,
                            onMarkRead: onMarkNotifRead,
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
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: _orangeDark, width: 1.5),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 18,
                                minHeight: 18,
                              ),
                              child: Text(
                                unreadCount > 9 ? '9+' : '$unreadCount',
                                style: const TextStyle(
                                  color: _orangeDark,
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
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.white,
                    child: Text(initial, style: const TextStyle(color: _orangeDark, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Card Saldo
        Positioned(
          top: 170,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: _orange.withValues(alpha: 0.14),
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
                        Icon(Icons.account_balance_wallet_rounded, size: 18, color: _orange),
                        SizedBox(width: 8),
                        Text(
                          'Saldo JasaMu',
                          style: TextStyle(color: Color(0xFF475569), fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Pemberi Kerja',
                        style: TextStyle(color: _orange, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  formatRupiah(saldo),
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
                    _buildIconAction(Icons.account_balance_wallet_outlined, 'Tarik Tunai'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 350),
      ],
    );
  }

  Widget _buildIconAction(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(14)),
          child: Icon(icon, color: _orange, size: 22),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
      ],
    );
  }

  Widget _buildTugasCard(BuildContext context, Map<String, dynamic> tugas, int index) {
    final bool isWaiting = tugas['isWaiting'] as bool? ?? true;
    final String? workerName = tugas['workerName'];
    final String statusStr = tugas['status'] ?? (isWaiting ? 'Menunggu pekerja' : 'Sedang dikerjakan');

    Color statusBg = const Color(0xFFFFF7ED);
    Color statusColor = _orange;
    if (statusStr == 'Selesai') {
      statusBg = const Color(0xFFF0FDF4);
      statusColor = const Color(0xFF16A34A);
    } else if (statusStr == 'Sedang dikerjakan' || statusStr == 'Proses') {
      statusBg = const Color(0xFFEFF6FF);
      statusColor = const Color(0xFF2563EB);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailTugasAktifPage(
                  tugas: tugas,
                  index: index,
                  currentUserData: userData,
                  onDelete: onDeleteTugas,
                  onEdit: onEditTugas,
                  onSelesaikan: () => onSelesaikanTugas?.call(tugas['id'] ?? index),
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        tugas['title'] ?? 'Pekerjaan',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF0F172A)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        statusStr,
                        style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  tugas['kategori'] ?? 'Umum',
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          workerName != null ? Icons.person_rounded : Icons.hourglass_empty_rounded,
                          size: 16,
                          color: workerName != null ? const Color(0xFF2563EB) : _orange,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          workerName != null ? 'Pekerja: $workerName' : 'Belum ada pekerja',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: workerName != null ? const Color(0xFF1E293B) : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      tugas['price'] ?? '',
                      style: const TextStyle(color: _orange, fontWeight: FontWeight.w800, fontSize: 15),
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

  Widget _buildEmptyState() {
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
              color: Color(0xFFFFF7ED),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.post_add_rounded, color: _orange, size: 36),
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum Ada Tugas Diposting',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tekan tombol + di bawah untuk memposting tugas pekerjaan jasa baru!',
            style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
