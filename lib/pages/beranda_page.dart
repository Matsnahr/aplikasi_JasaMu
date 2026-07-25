import 'package:flutter/material.dart';
import 'temukan_pekerjaan_page.dart';
import '../widgets/job_card.dart';

class BerandaPage extends StatelessWidget {
  final Map<String, dynamic> userData;
  final List<Map<String, dynamic>> tugasList;
  final int saldo;
  final Function(Map<String, dynamic>) onAmbilPekerjaan;

  const BerandaPage({
    super.key,
    required this.userData,
    required this.tugasList,
    required this.saldo,
    required this.onAmbilPekerjaan,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderSection(context),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sedang Dibutuhkan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 12),
                if (tugasList.where((t) => t['isWaiting'] == true).isEmpty)
                  const Text('Belum ada pekerjaan tersedia', style: TextStyle(color: Colors.grey)),
                ...tugasList.where((t) => t['isWaiting'] == true).map((tugas) {
                  return buildJobCard(
                    context,
                    tugas,
                    () => onAmbilPekerjaan(tugas),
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
    final String name = userData['name'] ?? 'Pengguna';
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : 'P';

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Gradient header background
        Container(
          height: 200,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(28),
              bottomRight: Radius.circular(28),
            ),
          ),
          padding: const EdgeInsets.only(
            top: 52,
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
                      const Text(
                        'Selamat Datang,',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.white,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: Color(0xFF1E3A8A),
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Search bar
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TemukanPekerjaanPage(
                        tugasList: tugasList,
                        onAmbilPekerjaan: onAmbilPekerjaan,
                      ),
                    ),
                  );
                },
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: const [
                      SizedBox(width: 16),
                      Icon(Icons.search, color: Color(0xFF64748B)),
                      SizedBox(width: 8),
                      Text(
                        'Temukan Pekerjaan',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 14,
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
          top: 180,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.07),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saldo Anda',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                Text(
                  'Rp $saldo',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildIconAction(Icons.add_circle_outline, 'Isi Saldo'),
                    _buildIconAction(Icons.arrow_downward, 'Minta'),
                    _buildIconAction(Icons.send_outlined, 'Kirim'),
                    _buildIconAction(
                      Icons.account_balance_wallet_outlined,
                      'Tarik Tunai',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 340),
      ],
    );
  }

  Widget _buildIconAction(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFF2563EB), size: 22),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF475569)),
        ),
      ],
    );
  }
}
