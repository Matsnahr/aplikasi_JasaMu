import 'package:flutter/material.dart';

class AktifitasPage extends StatelessWidget {
  final List<Map<String, dynamic>> aktivitasList;
  final int saldo;
  final Function(int) onSelesaikan;

  const AktifitasPage({
    super.key,
    required this.aktivitasList,
    required this.saldo,
    required this.onSelesaikan,
  });

  @override
  Widget build(BuildContext context) {
    final prosesList = aktivitasList.asMap().entries.where((e) => e.value['status'] != 'Selesai').toList();
    final selesaiList = aktivitasList.asMap().entries.where((e) => e.value['status'] == 'Selesai').toList();

    int totalPendapatan = 0;
    for (var task in selesaiList) {
      String priceStr = task.value['price'].toString().replaceAll(RegExp(r'[^0-9]'), '');
      totalPendapatan += int.tryParse(priceStr) ?? 0;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Riwayat Aktivitas',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Pekerjaan yang sudah kamu ambil',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 20),
          const Text(
            'Dalam Proses',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 12),
          if (prosesList.isEmpty)
            const Text('Tidak ada pekerjaan dalam proses', style: TextStyle(color: Colors.grey)),
          ...prosesList.map((entry) {
            final idx = entry.key;
            final tugas = entry.value;
            return _buildHistoryCard(
              tugas['title'] ?? '',
              'Proses',
              tugas['tanggal'] ?? '-',
              tugas['jam'] ?? '-',
              tugas['price'] ?? '-',
              isProcess: true,
              onTapSelesai: () => onSelesaikan(idx),
            );
          }),
          const SizedBox(height: 20),
          const Text(
            'Aktivitas Terbaru',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
          ),
          const SizedBox(height: 12),
          if (selesaiList.isEmpty)
            const Text('Belum ada aktivitas terbaru', style: TextStyle(color: Colors.grey)),
          ...selesaiList.map((entry) {
            final tugas = entry.value;
            return _buildHistoryCard(
              tugas['title'] ?? '',
              'Selesai',
              tugas['tanggal'] ?? '-',
              tugas['jam'] ?? '-',
              tugas['price'] ?? '-',
            );
          }),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2563EB).withValues(alpha: 0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Penghasilan',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Text(
                  'Rp $totalPendapatan',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Dari ${selesaiList.length} pekerjaan diselesaikan',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(
    String title,
    String status,
    String date,
    String duration,
    String price, {
    bool isProcess = false,
    VoidCallback? onTapSelesai,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isProcess ? const Color(0xFF2563EB) : Colors.grey.shade200,
          width: isProcess ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isProcess
                      ? const Color(0xFFEFF6FF)
                      : const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isProcess ? const Color(0xFF2563EB) : const Color(0xFF16A34A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tanggal: $date', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  Text('Durasi: $duration', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Pendapatan:', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  Text(
                    price,
                    style: const TextStyle(
                      color: Color(0xFF2563EB),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (isProcess) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onTapSelesai,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Selesaikan Pekerjaan', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
