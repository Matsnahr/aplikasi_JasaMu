import 'package:flutter/material.dart';
import 'chat_detail_page.dart';
import 'seleksi_pelamar_page.dart';
import '../widgets/app_image.dart';
import '../widgets/rating_dialog.dart';
import '../widgets/muhammadiyah_badge.dart';
import '../database/db_helper.dart';

class DetailTugasAktifPage extends StatelessWidget {
  final Map<String, dynamic> tugas;
  final int index;
  final Map<String, dynamic>? currentUserData;
  final Function(dynamic) onDelete;
  final Function(int, Map<String, dynamic>) onEdit;
  final VoidCallback? onSelesaikan;

  const DetailTugasAktifPage({
    super.key,
    required this.tugas,
    required this.index,
    this.currentUserData,
    required this.onDelete,
    required this.onEdit,
    this.onSelesaikan,
  });

  static const Color _orange = Color(0xFFEA580C);

  @override
  Widget build(BuildContext context) {
    final bool isWaiting = tugas['isWaiting'] as bool? ?? true;
    final String? workerName = tugas['workerName'];
    final String statusStr = tugas['status'] ?? (isWaiting ? 'Menunggu pekerja' : 'Sedang dikerjakan');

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
          'Detail Tugas',
          style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Header Card dengan status
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: statusStr == 'Selesai'
                      ? [const Color(0xFF14532D), const Color(0xFF16A34A)]
                      : (isWaiting
                          ? [const Color(0xFF9A3412), _orange]
                          : [const Color(0xFF1E3A8A), const Color(0xFF2563EB)]),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          tugas['title'] ?? '',
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusStr,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tugas['price'] ?? '',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 28),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card Informasi Pekerja (Sinkronisasi dengan Pekerja)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: _cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Informasi Pekerja',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B)),
                  ),
                  const SizedBox(height: 12),
                  if (workerName != null && workerName.isNotEmpty) ...[
                    Builder(builder: (context) {
                      final bool isWorkerMuhammadiyah = (tugas['workerKtam']?.toString().isNotEmpty ?? false) ||
                          DbHelper().isUserMuhammadiyahByNameOrPhone(name: workerName, phone: tugas['workerPhone']);

                      return Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: const Color(0xFFDBEAFE),
                            child: Text(
                              workerName[0].toUpperCase(),
                              style: const TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        workerName,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B)),
                                      ),
                                    ),
                                    if (isWorkerMuhammadiyah) ...[
                                      const SizedBox(width: 6),
                                      const MuhammadiyahBadge(isCompact: true, isMitra: true),
                                    ],
                                  ],
                                ),
                                Text(
                                  'Pekerja Aktif • ${tugas['workerPhone'] ?? '08xxx'}',
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusStr == 'Selesai' ? const Color(0xFFF0FDF4) : const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              statusStr,
                              style: TextStyle(
                                color: statusStr == 'Selesai' ? const Color(0xFF16A34A) : const Color(0xFF2563EB),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatDetailPage(
                                currentUserData: currentUserData,
                                contactName: workerName,
                                contactPhone: tugas['workerPhone'],
                                tugas: tugas,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16),
                        label: const Text('Chat Pekerja', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF2563EB),
                          side: const BorderSide(color: Color(0xFF2563EB)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ] else ...[
                    Row(
                      children: const [
                        Icon(Icons.schedule_rounded, color: _orange, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Belum ada pekerja yang mengambil tugas ini.',
                            style: TextStyle(color: Color(0xFF64748B), fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    if (tugas['tipeRekrutmen'] == 'Verifikasi') ...[
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SeleksiPelamarPage(
                                  tugas: tugas,
                                  employerPhone: currentUserData?['phone'] ?? '',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.people_alt_rounded, size: 18),
                          label: const Text(
                            'Seleksi Pelamar Pekerja',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Info Lokasi
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: _cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Lokasi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B))),
                  const SizedBox(height: 16),
                  if ((tugas['lokasiTujuan'] ?? '').toString().isNotEmpty && tugas['lokasiTujuan'] != '-') ...[
                    _buildLokasiRow(
                      icon: Icons.trip_origin_rounded,
                      color: const Color(0xFF2563EB),
                      label: 'Lokasi Awal',
                      value: tugas['lokasiAwal'] ?? tugas['client'] ?? '-',
                      showLine: true,
                    ),
                    const SizedBox(height: 8),
                    _buildLokasiRow(
                      icon: Icons.location_on_rounded,
                      color: _orange,
                      label: 'Lokasi Tujuan',
                      value: tugas['lokasiTujuan'] ?? '-',
                      showLine: false,
                    ),
                  ] else ...[
                    _buildLokasiRow(
                      icon: Icons.location_on_rounded,
                      color: const Color(0xFF2563EB),
                      label: 'Lokasi Pekerjaan',
                      value: tugas['lokasiAwal'] ?? tugas['client'] ?? '-',
                      showLine: false,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Info Waktu
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: _cardDecoration(),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xFFFFF7ED), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.calendar_today_rounded, color: _orange, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Jadwal', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      Text(
                        '${tugas['tanggal'] ?? '-'}  ${tugas['jam'] ?? ''}',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF1E293B)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Card Rincian Pembayaran & Pajak Aplikasi
            Builder(builder: (context) {
              final String priceStr = (tugas['price'] ?? '0').toString().replaceAll(RegExp(r'[^0-9]'), '');
              final int upahVal = int.tryParse(priceStr) ?? 0;
              final bool isWorkerKtam = (tugas['workerKtam']?.toString().isNotEmpty ?? false) ||
                  DbHelper().isUserMuhammadiyahByNameOrPhone(
                    name: tugas['workerName'],
                    phone: tugas['workerPhone'],
                  );
              final double taxRate = tugas['taxRate'] != null
                  ? (tugas['taxRate'] as num).toDouble()
                  : (isWorkerKtam ? 0.05 : 0.10);
              final int taxAmount = tugas['taxAmount'] != null
                  ? (tugas['taxAmount'] as num).toInt()
                  : (upahVal * taxRate).round();
              final int netEarnings = tugas['netEarnings'] != null
                  ? (tugas['netEarnings'] as num).toInt()
                  : (upahVal - taxAmount);

              String fmt(int val) {
                String s = val.toString();
                String res = '';
                int c = 0;
                for (int i = s.length - 1; i >= 0; i--) {
                  if (c > 0 && c % 3 == 0) res = '.$res';
                  res = s[i] + res;
                  c++;
                }
                return 'Rp $res';
              }

              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: _cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Rincian Pembayaran & Pajak',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF1E293B)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isWorkerKtam ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isWorkerKtam ? const Color(0xFF6EE7B7) : const Color(0xFFCBD5E1),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            isWorkerKtam ? 'Pajak KTAM 5%' : 'Pajak Umum 10%',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isWorkerKtam ? const Color(0xFF047857) : const Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Upah Bruto', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                        Text(tugas['price'] ?? 'Rp 0', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1E293B))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Text('Potongan Pajak Aplikasi ', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                              Text(
                                isWorkerKtam ? '(5% KTAM)' : '(10% Umum)',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isWorkerKtam ? const Color(0xFF16A34A) : const Color(0xFFEA580C),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '- ${fmt(taxAmount)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: isWorkerKtam ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(height: 1, thickness: 0.8, color: Color(0xFFE2E8F0)),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Pendapatan Bersih Mitra',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                        ),
                        Text(
                          fmt(netEarnings),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),

            // Detail Order
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: _cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Detail Pekerjaan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B))),
                  const SizedBox(height: 8),
                  Text(
                    tugas['detail'] ?? '-',
                    style: const TextStyle(color: Color(0xFF64748B), fontSize: 13, height: 1.6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Foto Bukti Penyelesaian (dari Pekerja) - hanya tampil jika selesai & ada foto
            if (statusStr == 'Selesai') ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: _cardDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.verified_rounded, color: Color(0xFF16A34A), size: 18),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Foto Bukti Penyelesaian',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if ((tugas['proofPhotoPath'] ?? '').toString().isNotEmpty)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AppImage(
                          path: tugas['proofPhotoPath'].toString(),
                          width: double.infinity,
                          height: 200,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.image_not_supported_rounded, size: 36, color: Colors.grey),
                            SizedBox(height: 6),
                            Text('Pekerja tidak melampirkan foto bukti', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ),
                    const SizedBox(height: 14),
                    // Tampilan / Tombol Beri Rating
                    if (tugas['rating'] != null)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Row(
                                      children: List.generate(5, (starIdx) {
                                        final rVal = (tugas['rating'] as num?)?.toInt() ?? 5;
                                        return Icon(
                                          starIdx < rVal ? Icons.star_rounded : Icons.star_outline_rounded,
                                          size: 18,
                                          color: starIdx < rVal ? Colors.amber : Colors.grey.shade400,
                                        );
                                      }),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${tugas['rating']}.0',
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFB45309)),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text('Rating Diberikan', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFB45309))),
                                ),
                              ],
                            ),
                            if ((tugas['ratingComment'] ?? '').toString().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                '"${tugas['ratingComment']}"',
                                style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Color(0xFF451A03)),
                              ),
                            ],
                          ],
                        ),
                      )
                    else if ((tugas['workerName'] ?? '').toString().isNotEmpty)
                      Builder(
                        builder: (ctx) => SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              String wName = tugas['workerName']?.toString() ?? '';
                              String wPhone = tugas['workerPhone']?.toString() ?? '';
                              if (wPhone.isEmpty) {
                                final accepted = DbHelper.parseAcceptedWorkers(tugas['acceptedWorkers']);
                                if (accepted.isNotEmpty) {
                                  wPhone = accepted.map((w) => w['phone']).where((p) => p != null && p.toString().isNotEmpty).join(', ');
                                }
                              }
                              if (wName.isEmpty) wName = 'Pekerja';
                              RatingDialog.show(
                                ctx,
                                taskId: tugas['id']?.toString() ?? '',
                                taskTitle: tugas['title']?.toString() ?? 'Pekerjaan',
                                workerName: wName,
                                workerPhone: wPhone,
                                onRatingSubmitted: () {
                                  tugas['rating'] = 5;
                                },
                              );
                            },
                            icon: const Icon(Icons.star_rounded, size: 18),
                            label: const Text('Beri Rating Pekerja', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFACC15),
                              foregroundColor: const Color(0xFF713F12),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],

            // Tombol Tandai Selesai (Jika sedang dikerjakan)
            if (statusStr == 'Sedang dikerjakan' && onSelesaikan != null) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    onSelesaikan!();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tugas berhasil ditandai Selesai! Status disinkronkan dengan Pekerja.'),
                        backgroundColor: Color(0xFF16A34A),
                      ),
                    );
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                  label: const Text('Tandai Pekerjaan Selesai', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Buttons: Edit & Delete
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showEditDialog(context),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _orange,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: _orange),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _confirmDelete(context),
                    icon: const Icon(Icons.cancel_outlined, size: 18, color: Colors.white),
                    label: const Text('Batalkan / Hapus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDC2626),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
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

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 3))],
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
            if (showLine) Container(width: 2, height: 30, margin: const EdgeInsets.symmetric(vertical: 2), color: Colors.grey.shade300),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1E293B))),
            ],
          ),
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context) {
    final title = tugas['title'] ?? 'Pekerjaan';
    final accepted = DbHelper.parseAcceptedWorkers(
      tugas['acceptedWorkers'],
      fallbackWorkerName: tugas['workerName'],
      fallbackWorkerPhone: tugas['workerPhone'],
    );
    final hasWorker = accepted.isNotEmpty;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.cancel_outlined, color: Color(0xFFDC2626), size: 24),
            SizedBox(width: 8),
            Text('Batalkan Tugas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Yakin ingin membatalkan & menghapus tugas "$title"?', style: const TextStyle(fontSize: 14, color: Color(0xFF334155))),
            if (hasWorker) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: const Text(
                  'Pekerja yang telah diterima akan otomatis menerima notifikasi bahwa pekerjaan dibatalkan.',
                  style: TextStyle(fontSize: 11, color: Color(0xFF991B1B)),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () {
              onDelete(tugas['id'] ?? index);
              Navigator.pop(ctx);    // Tutup dialog
              Navigator.pop(context); // Kembali ke beranda
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pekerjaan berhasil dibatalkan dan dihapus'), backgroundColor: Color(0xFFDC2626)),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Batalkan Tugas', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    final titleCtrl = TextEditingController(text: tugas['title']);
    final detailCtrl = TextEditingController(text: tugas['detail']);
    final priceCtrl = TextEditingController(text: (tugas['price'] ?? '').replaceAll('Rp ', '').replaceAll('.', ''));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Edit Tugas', style: TextStyle(fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Nama Tugas', style: TextStyle(fontSize: 12, color: _orange, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _orange)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Detail', style: TextStyle(fontSize: 12, color: _orange, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextField(
                controller: detailCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _orange)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Upah (Rp)', style: TextStyle(fontSize: 12, color: _orange, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: _orange)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              final updated = Map<String, dynamic>.from(tugas);
              updated['title'] = titleCtrl.text;
              updated['detail'] = detailCtrl.text;
              updated['price'] = 'Rp ${priceCtrl.text}';
              onEdit(index, updated);
              Navigator.pop(ctx);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Tugas berhasil diperbarui'), backgroundColor: _orange),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: _orange, elevation: 0),
            child: const Text('Simpan', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
