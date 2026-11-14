import 'package:flutter/material.dart';
import '../pages/detail_tugas_page.dart';
import '../database/db_helper.dart';
import 'muhammadiyah_badge.dart';

// Helper icon & warna profesional berdasarkan kategori
class KategoriStyle {
  final IconData icon;
  final Color primary;
  final Color bg;

  const KategoriStyle({required this.icon, required this.primary, required this.bg});
}

KategoriStyle getKategoriStyle(String kategori) {
  final kat = kategori.toLowerCase();
  if (kat.contains('kebersihan') || kat.contains('cleaning') || kat.contains('bersih')) {
    return const KategoriStyle(
      icon: Icons.cleaning_services_rounded,
      primary: Color(0xFF0891B2), // cyan
      bg: Color(0xFFECFEFF),
    );
  } else if (kat.contains('angkut') || kat.contains('tenaga') || kat.contains('moving')) {
    return const KategoriStyle(
      icon: Icons.local_shipping_rounded,
      primary: Color(0xFFD97706), // amber
      bg: Color(0xFFFFFBEB),
    );
  } else if (kat.contains('kurir') || kat.contains('titip') || kat.contains('antrean') || kat.contains('errands')) {
    return const KategoriStyle(
      icon: Icons.directions_run_rounded,
      primary: Color(0xFF4F46E5), // indigo
      bg: Color(0xFFEEF2FF),
    );
  } else if (kat.contains('tukang') || kat.contains('perbaikan') || kat.contains('handyman')) {
    return const KategoriStyle(
      icon: Icons.home_repair_service_rounded,
      primary: Color(0xFFEA580C), // orange
      bg: Color(0xFFFFF7ED),
    );
  } else if (kat.contains('halaman') || kat.contains('outdoor') || kat.contains('yard')) {
    return const KategoriStyle(
      icon: Icons.park_rounded,
      primary: Color(0xFF059669), // emerald
      bg: Color(0xFFECFDF5),
    );
  } else if (kat.contains('digital') || kat.contains('elektronik') || kat.contains('tech')) {
    return const KategoriStyle(
      icon: Icons.devices_rounded,
      primary: Color(0xFF7C3AED), // violet
      bg: Color(0xFFF5F3FF),
    );
  } else if (kat.contains('serabutan') || kat.contains('acara') || kat.contains('events')) {
    return const KategoriStyle(
      icon: Icons.event_available_rounded,
      primary: Color(0xFFE11D48), // rose
      bg: Color(0xFFFFF1F2),
    );
  } else if (kat.contains('persyarikatan') || kat.contains('muhammadiyah')) {
    return const KategoriStyle(
      icon: Icons.wb_sunny_rounded,
      primary: Color(0xFF047857), // emerald/green
      bg: Color(0xFFECFDF5),
    );
  }
  return const KategoriStyle(
    icon: Icons.work_rounded,
    primary: Color(0xFF2563EB), // blue
    bg: Color(0xFFEFF6FF),
  );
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
  final employerPhone = (tugas['employerPhone'] ?? '').toString();
  final bool isClientMuhammadiyah = (tugas['employerKtam']?.toString().isNotEmpty ?? false) ||
      DbHelper().isUserMuhammadiyahByNameOrPhone(name: client, phone: employerPhone);

  // Field baru: kategori pekerjaan & tipe rekrutmen
  final String kategoriPekerjaan = tugas['kategoriPekerjaan']?.toString() ?? 'Umum';
  final String tipeRekrutmen = tugas['tipeRekrutmen']?.toString() ?? 'Bebas';
  final bool isVerifikasi = tipeRekrutmen == 'Verifikasi';
  final bool isPersyarikatan = kategoriPekerjaan == 'Persyarikatan';

  // Kuota pekerja
  final int kuota = (tugas['kuotaPekerja'] as num?)?.toInt() ?? 1;
  final accepted = DbHelper.parseAcceptedWorkers(
    tugas['acceptedWorkers'],
    fallbackWorkerName: tugas['workerName'],
    fallbackWorkerPhone: tugas['workerPhone'],
    fallbackWorkerKtam: tugas['workerKtam'],
  );
  final int filledCount = accepted.length;
  final int sisaKuota = kuota - filledCount;

  final KategoriStyle katStyle = getKategoriStyle(kategori);

  return Container(
    margin: const EdgeInsets.only(bottom: 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: isPersyarikatan ? const Color(0xFF6EE7B7) : const Color(0xFFF1F5F9),
        width: isPersyarikatan ? 1.4 : 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: isPersyarikatan
              ? const Color(0xFF047857).withValues(alpha: 0.08)
              : const Color(0xFF0F172A).withValues(alpha: 0.05),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Prioritas Instansi Muhammadiyah
            if (isPersyarikatan)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: const BoxDecoration(
                  color: Color(0xFFECFDF5),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(19),
                    topRight: Radius.circular(19),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.workspace_premium_rounded, size: 13, color: Color(0xFF047857)),
                    SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        'Prioritas Utama • Pekerjaan dari Instansi Muhammadiyah',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF047857),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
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
                          color: katStyle.bg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: katStyle.primary.withValues(alpha: 0.18),
                            width: 1.2,
                          ),
                        ),
                        child: Icon(
                          katStyle.icon,
                          color: katStyle.primary,
                          size: 23,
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
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 6,
                              runSpacing: 4,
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
                                Text(
                                  '•  $client',
                                  style: const TextStyle(
                                    color: Color(0xFF64748B),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (isClientMuhammadiyah)
                                  const MuhammadiyahBadge(isCompact: true),
                                // Badge Kuota Pekerja
                                if (kuota > 1)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: const Color(0xFFBFDBFE), width: 0.8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.group_rounded, size: 10, color: Color(0xFF2563EB)),
                                        const SizedBox(width: 3),
                                        Text(
                                          sisaKuota > 0 ? '$sisaKuota/$kuota kuota' : 'Kuota Penuh',
                                          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8)),
                                        ),
                                      ],
                                    ),
                                  ),
                                // Badge Persyarikatan
                                if (isPersyarikatan)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECFDF5),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: const Color(0xFF6EE7B7), width: 0.8),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.wb_sunny_rounded, size: 10, color: Color(0xFF047857)),
                                        SizedBox(width: 3),
                                        Text(
                                          'Instansi Muhammadiyah',
                                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF047857)),
                                        ),
                                      ],
                                    ),
                                  ),
                                // Badge Verifikasi
                                if (isVerifikasi)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF7ED),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: const Color(0xFFFED7AA), width: 0.8),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.how_to_reg_rounded, size: 10, color: Color(0xFFEA580C)),
                                        SizedBox(width: 3),
                                        Text(
                                          'Verifikasi',
                                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFFEA580C)),
                                        ),
                                      ],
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
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: (tugas['metodePembayaran'] == 'Saldo JasaMu' || tugas['metode'] == 'Saldo JasaMu')
                              ? const Color(0xFFFFF7ED)
                              : const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: (tugas['metodePembayaran'] == 'Saldo JasaMu' || tugas['metode'] == 'Saldo JasaMu')
                                ? const Color(0xFFFED7AA)
                                : const Color(0xFFBBF7D0),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              (tugas['metodePembayaran'] == 'Saldo JasaMu' || tugas['metode'] == 'Saldo JasaMu')
                                  ? Icons.account_balance_wallet_rounded
                                  : Icons.payments_rounded,
                              size: 11,
                              color: (tugas['metodePembayaran'] == 'Saldo JasaMu' || tugas['metode'] == 'Saldo JasaMu')
                                  ? const Color(0xFFEA580C)
                                  : const Color(0xFF16A34A),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              (tugas['metodePembayaran'] == 'Saldo JasaMu' || tugas['metode'] == 'Saldo JasaMu')
                                  ? 'Saldo'
                                  : 'Tunai',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: (tugas['metodePembayaran'] == 'Saldo JasaMu' || tugas['metode'] == 'Saldo JasaMu')
                                    ? const Color(0xFFEA580C)
                                    : const Color(0xFF16A34A),
                              ),
                            ),
                          ],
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
                  child: lokasiTujuan.isNotEmpty
                      ? Row(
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
                        )
                      : Row(
                          children: [
                            const Icon(
                              Icons.location_on_rounded,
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
                          ],
                        ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  ),
),
);
}
