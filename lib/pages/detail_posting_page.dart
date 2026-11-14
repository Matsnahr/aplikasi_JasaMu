import 'package:flutter/material.dart';
import '../widgets/app_image.dart';

class DetailPostingPage extends StatelessWidget {
  final String kategori;
  final String namaPekerjaan;
  final String detail;
  final String lokasiAwal;
  final String lokasiTujuan;
  final DateTime? tanggal;
  final TimeOfDay? jam;
  final String upah;

  final String? fotoPath;
  final String? metodePembayaran;
  final String kategoriPekerjaan;
  final String tipeRekrutmen;
  final int kuotaPekerja;

  const DetailPostingPage({
    super.key,
    required this.kategori,
    required this.namaPekerjaan,
    required this.detail,
    required this.lokasiAwal,
    required this.lokasiTujuan,
    this.tanggal,
    this.jam,
    required this.upah,
    this.fotoPath,
    this.metodePembayaran,
    this.kategoriPekerjaan = 'Umum',
    this.tipeRekrutmen = 'Bebas',
    this.kuotaPekerja = 1,
  });

  static const Color _orange = Color(0xFFEA580C);

  String _formatTanggal(DateTime? date) {
    if (date == null) return '-';
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Posting Tugas',
          style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Foto pekerjaan
            Builder(builder: (context) {
              final hasPhoto = fotoPath != null && fotoPath!.isNotEmpty;
              return Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                  border: hasPhoto
                      ? Border.all(color: _orange.withValues(alpha: 0.4), width: 2)
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(hasPhoto ? 14 : 16),
                  child: hasPhoto
                      ? AppImage(path: fotoPath!, fit: BoxFit.cover)
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_outlined, size: 60, color: Colors.grey.shade400),
                            const SizedBox(height: 8),
                            Text('Tidak ada foto dilampirkan', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                          ],
                        ),
                ),
              );
            }),
            const SizedBox(height: 20),

            // Job name card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$kategori • $namaPekerjaan',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
                  ),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  // Lokasi
                  if (lokasiTujuan.isNotEmpty) ...[
                    _buildLokasiRow(
                      icon: Icons.trip_origin,
                      color: const Color(0xFF2563EB),
                      label: 'Lokasi Jemput',
                      value: lokasiAwal,
                      showLine: true,
                    ),
                    const SizedBox(height: 4),
                    _buildLokasiRow(
                      icon: Icons.location_on,
                      color: _orange,
                      label: 'Lokasi Tujuan',
                      value: lokasiTujuan,
                      showLine: false,
                    ),
                  ] else ...[
                    _buildLokasiRow(
                      icon: Icons.location_on_rounded,
                      color: const Color(0xFF2563EB),
                      label: 'Lokasi Pekerjaan',
                      value: lokasiAwal,
                      showLine: false,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tanggal & Jam
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined, color: _orange, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        _formatTanggal(tanggal),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF1E293B)),
                      ),
                    ],
                  ),
                  if (jam != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        jam!.format(context),
                        style: const TextStyle(color: _orange, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Detail Order
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Detail Order', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
                  const SizedBox(height: 8),
                  Text(
                    detail.isEmpty ? '-' : detail,
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Upah
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Upah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
                      if (metodePembayaran != null) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              metodePembayaran == 'Saldo JasaMu' ? Icons.account_balance_wallet_rounded : Icons.payments_rounded,
                              size: 12,
                              color: metodePembayaran == 'Saldo JasaMu' ? _orange : const Color(0xFF16A34A),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              metodePembayaran!,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: metodePembayaran == 'Saldo JasaMu' ? _orange : const Color(0xFF16A34A),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                  Text(
                    'Rp $upah',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: _orange),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Card Kategori Pekerjaan & Tipe Rekrutmen
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Pengaturan Rekrutmen', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
                  const SizedBox(height: 14),
                  // Kategori Pekerjaan
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: kategoriPekerjaan == 'Persyarikatan'
                              ? const Color(0xFFECFDF5)
                              : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          kategoriPekerjaan == 'Persyarikatan'
                              ? Icons.wb_sunny_rounded
                              : Icons.public_rounded,
                          size: 18,
                          color: kategoriPekerjaan == 'Persyarikatan'
                              ? const Color(0xFF047857)
                              : const Color(0xFF2563EB),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Kategori Pekerjaan', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            Text(
                              kategoriPekerjaan == 'Persyarikatan'
                                  ? 'Persyarikatan (Instansi Muhammadiyah)'
                                  : 'Umum',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: kategoriPekerjaan == 'Persyarikatan'
                                    ? const Color(0xFF047857)
                                    : const Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  // Tipe Rekrutmen
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: tipeRekrutmen == 'Verifikasi'
                              ? const Color(0xFFFFF7ED)
                              : const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          tipeRekrutmen == 'Verifikasi'
                              ? Icons.how_to_reg_rounded
                              : Icons.flash_on_rounded,
                          size: 18,
                          color: tipeRekrutmen == 'Verifikasi'
                              ? const Color(0xFFEA580C)
                              : const Color(0xFF2563EB),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Tipe Rekrutmen', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            Text(
                              tipeRekrutmen,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: tipeRekrutmen == 'Verifikasi'
                                    ? const Color(0xFFEA580C)
                                    : const Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  // Jumlah Orang yang Dibutuhkan
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.group_rounded,
                          size: 18,
                          color: Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Jumlah Dibutuhkan', style: TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                            Text(
                              '$kuotaPekerja Orang',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.grey),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Edit', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Kembali ke root (beranda pemberi kerja)
                      Navigator.of(context).popUntil((route) => route.isFirst);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Tugas berhasil diposting!'),
                          backgroundColor: Color(0xFFEA580C),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _orange,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: const Text('Posting', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildLokasiRow({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
    required bool showLine,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(icon, color: color, size: 18),
            if (showLine)
              Container(
                width: 2,
                height: 24,
                margin: const EdgeInsets.symmetric(vertical: 2),
                color: Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1E293B))),
            ],
          ),
        ),
      ],
    );
  }
}
