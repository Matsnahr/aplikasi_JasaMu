import 'package:flutter/material.dart';
import '../pages/detail_tugas_page.dart';

// Helper icon & warna berdasarkan kategori
IconData _getKategoriIcon(String kategori) {
  final kat = kategori.toLowerCase();
  if (kat.contains('kebersihan') || kat.contains('cleaning') || kat.contains('bersih')) {
    return Icons.cleaning_services_rounded;
  } else if (kat.contains('angkut') || kat.contains('tenaga') || kat.contains('moving')) {
    return Icons.local_shipping_rounded;
  } else if (kat.contains('kurir') || kat.contains('titip') || kat.contains('antrean') || kat.contains('errands')) {
    return Icons.directions_run_rounded;
  } else if (kat.contains('tukang') || kat.contains('perbaikan') || kat.contains('handyman')) {
    return Icons.home_repair_service_rounded;
  } else if (kat.contains('halaman') || kat.contains('outdoor') || kat.contains('yard')) {
    return Icons.park_rounded;
  } else if (kat.contains('digital') || kat.contains('elektronik') || kat.contains('tech')) {
    return Icons.devices_rounded;
  } else if (kat.contains('serabutan') || kat.contains('acara') || kat.contains('events')) {
    return Icons.event_available_rounded;
  }
  return Icons.work_rounded;
}

// Widget Card Pekerjaan Elegant & Profesional (Digunakan di Beranda & Pencarian)
Widget buildJobCard(
  BuildContext context,
  Map<String, dynamic> tugas,
  VoidCallback onAmbil, {
  Map<String, dynamic>? currentUserData,
}) {
  final title = tugas['title'] ?? 'Pekerjaan JasaMu';
  final kategori = tugas['kategori'] ?? 'Umum';
  final lokasiAwal = tugas['lokasiAwal'] ?? '';
  final lokasiTujuan = tugas['lokasiTujuan'] ?? '';
  final price = tugas['price'] ?? 'Rp 0';
  final client = tugas['client'] ?? 'Pemberi Kerja';

  final IconData katIcon = _getKategoriIcon(kategori);

  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFF1F5F9), width: 1.2),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.05),
          blurRadius: 16,
          offset: const Offset(0, 5),
        ),
      ],
    ),
    child: Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        splashColor: const Color(0xFF2563EB).withValues(alpha: 0.06),
        highlightColor: Colors.transparent,
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailTugasPage(
                tugas: tugas,
                onAmbil: onAmbil,
                currentUserData: currentUserData,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card: Icon + Title + Category + Price
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      katIcon,
                      color: const Color(0xFF2563EB),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: Color(0xFF0F172A),
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                kategori,
                                style: const TextStyle(
                                  color: Color(0xFF475569),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '•  $client',
                              style: const TextStyle(
                                color: Color(0xFF94A3B8),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          price,
                          style: const TextStyle(
                            color: Color(0xFF1E40AF),
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: (tugas['metodePembayaran'] == 'Saldo JasaMu' || tugas['metode'] == 'Saldo JasaMu')
                              ? const Color(0xFFFFF7ED)
                              : const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          (tugas['metodePembayaran'] == 'Saldo JasaMu' || tugas['metode'] == 'Saldo JasaMu')
                              ? '💳 Saldo'
                              : '💵 Cash',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: (tugas['metodePembayaran'] == 'Saldo JasaMu' || tugas['metode'] == 'Saldo JasaMu')
                                ? const Color(0xFFEA580C)
                                : const Color(0xFF16A34A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Route Location Section
              if (lokasiAwal.isNotEmpty || lokasiTujuan.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.trip_origin_rounded,
                        size: 14,
                        color: Color(0xFF2563EB),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          lokasiAwal,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF334155),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                      const Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: Color(0xFFEA580C),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          lokasiTujuan,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF334155),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
