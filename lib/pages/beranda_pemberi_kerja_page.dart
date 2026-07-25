import 'package:flutter/material.dart';
import 'detail_tugas_aktif_page.dart';

class BerandaPemberiKerjaPage extends StatelessWidget {
  final Map<String, dynamic> userData;
  final List<Map<String, dynamic>> tugasList;
  final Function(int) onDeleteTugas;
  final Function(int, Map<String, dynamic>) onEditTugas;

  const BerandaPemberiKerjaPage({
    super.key,
    required this.userData,
    required this.tugasList,
    required this.onDeleteTugas,
    required this.onEditTugas,
  });

  static const Color _orange = Color(0xFFEA580C);
  static const Color _orangeDark = Color(0xFF9A3412);

  @override
  Widget build(BuildContext context) {
    final String name = userData['name'] ?? 'Pengguna';

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderSection(name),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Tugas Aktif',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFFED7AA)),
                      ),
                      child: Text(
                        '${tugasList.length} tugas',
                        style: const TextStyle(color: _orange, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Daftar tugas dari state
                if (tugasList.isEmpty)
                  _buildEmptyState()
                else ...[
                  ...tugasList.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final tugas = entry.value;
                    return _buildTugasCard(context, tugas, idx);
                  }),
                  _buildEmptyState(),
                ],
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(String name) {
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : 'P';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 180,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [_orangeDark, _orange],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
          ),
          padding: const EdgeInsets.only(top: 52, left: 20, right: 20, bottom: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mode Pemberi Kerja', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('🔶 Pemberi Kerja Aktif', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), shape: BoxShape.circle),
                        child: const Icon(Icons.notifications_outlined, color: Colors.white, size: 22),
                      ),
                      Positioned(
                        right: 6, top: 6,
                        child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white,
                    child: Text(initial, style: const TextStyle(color: _orangeDark, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Card Saldo
        Positioned(
          top: 160,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: _orange.withValues(alpha: 0.12), blurRadius: 20, offset: const Offset(0, 6))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Saldo Anda', style: TextStyle(color: Colors.grey, fontSize: 12)),
                const Text('Rp 300.000', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildIconAction(Icons.add_circle_outline, 'Isi Saldo'),
                    _buildIconAction(Icons.arrow_downward, 'Minta'),
                    _buildIconAction(Icons.send_outlined, 'Kirim'),
                    _buildIconAction(Icons.account_balance_wallet_outlined, 'Tarik Tunai'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 330),
      ],
    );
  }

  Widget _buildIconAction(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: _orange, size: 22),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF475569))),
      ],
    );
  }

  Widget _buildTugasCard(BuildContext context, Map<String, dynamic> tugas, int index) {
    final bool isWaiting = tugas['isWaiting'] as bool? ?? true;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailTugasAktifPage(
              tugas: tugas,
              index: index,
              onDelete: onDeleteTugas,
              onEdit: onEditTugas,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tugas['title'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
                  const SizedBox(height: 4),
                  Text('${tugas['time']} • ${tugas['client']}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 8),
                  Text(tugas['price'] ?? '', style: const TextStyle(color: _orange, fontWeight: FontWeight.bold, fontSize: 14)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: isWaiting ? const Color(0xFFFFF7ED) : const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    tugas['status'] ?? '',
                    style: TextStyle(
                      fontSize: 11, fontWeight: FontWeight.bold,
                      color: isWaiting ? _orange : const Color(0xFF16A34A),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFED7AA)),
      ),
      child: Column(
        children: const [
          Icon(Icons.construction, color: _orange, size: 28),
          SizedBox(height: 8),
          Text('Belum ada tugas lain', style: TextStyle(fontWeight: FontWeight.bold, color: _orange, fontSize: 14)),
          SizedBox(height: 4),
          Text(
            'Tekan + di bagian bawah untuk buat tugas baru!',
            style: TextStyle(fontSize: 12, color: Color(0xFF92400E)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
