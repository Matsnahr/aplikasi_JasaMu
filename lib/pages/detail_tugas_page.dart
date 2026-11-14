import 'package:flutter/material.dart';
import 'chat_detail_page.dart';
import '../widgets/app_image.dart';
import '../widgets/muhammadiyah_badge.dart';
import '../database/db_helper.dart';
class DetailTugasPage extends StatefulWidget {
  final Map<String, dynamic> tugas;
  final VoidCallback onAmbil;
  final Map<String, dynamic>? currentUserData;
  /// Callback dipanggil saat mitra mengajukan diri (mode Verifikasi)
  final Future<void> Function(Map<String, dynamic> applicantData)? onAjukanDiri;

  const DetailTugasPage({
    super.key,
    required this.tugas,
    required this.onAmbil,
    this.currentUserData,
    this.onAjukanDiri,
  });

  @override
  State<DetailTugasPage> createState() => _DetailTugasPageState();
}

class _DetailTugasPageState extends State<DetailTugasPage> {
  bool _hasApplied = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _checkApplicationStatus();
  }

  Future<void> _checkApplicationStatus() async {
    final taskId = widget.tugas['id']?.toString() ?? '';
    if (taskId.isEmpty) return;

    final myPhone = widget.currentUserData?['phone']?.toString() ?? '';
    final normPhone = DbHelper.normalizePhone(myPhone);

    final applicants = await DbHelper().getApplicantsForTask(taskId);
    final applied = applicants.any(
      (a) => DbHelper.normalizePhone(a['phone']?.toString() ?? '') == normPhone,
    );

    if (mounted) {
      setState(() => _hasApplied = applied);
    }
  }

  Future<void> _handleAjukanDiri() async {
    final myPhone = widget.currentUserData?['phone']?.toString() ?? '';
    final myName = widget.currentUserData?['name']?.toString() ?? 'Mitra';
    final myKtam = widget.currentUserData?['ktamPhotoPath']?.toString() ?? '';
    final taskId = widget.tugas['id']?.toString() ?? '';
    final taskTitle = widget.tugas['title']?.toString() ?? 'Pekerjaan';
    final employerPhone = widget.tugas['employerPhone']?.toString() ?? '';

    setState(() => _isSubmitting = true);

    final applicantData = {
      'phone': myPhone,
      'name': myName,
      'ktam': myKtam,
      'appliedAt': DateTime.now().toIso8601String(),
    };

    if (widget.onAjukanDiri != null) {
      await widget.onAjukanDiri!(applicantData);
    } else {
      await DbHelper().addApplicant(taskId, applicantData);
    }

    // Kirim notifikasi ke pemberi kerja
    if (employerPhone.isNotEmpty) {
      await DbHelper().addNotification(
        targetPhone: employerPhone,
        title: 'Pelamar Baru!',
        body: '$myName telah mengajukan diri untuk pekerjaan "$taskTitle". Silakan cek daftar pelamar.',
        type: 'pelamar_baru',
        taskId: taskId,
      );
    }

    if (mounted) {
      setState(() {
        _isSubmitting = false;
        _hasApplied = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lamaran berhasil diajukan! Tunggu pemberi kerja memilih.'),
          backgroundColor: Color(0xFF047857),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.tugas['title'] ?? '';
    final kategori = widget.tugas['kategori'] ?? '';
    final client = widget.tugas['client'] ?? 'Pemberi Kerja';
    final employerPhone = widget.tugas['employerPhone'] ?? '';
    final lokasiAwal = widget.tugas['lokasiAwal'] ?? '-';
    final lokasiTujuan = widget.tugas['lokasiTujuan'] ?? '-';
    final tanggal = widget.tugas['tanggal'] ?? '-';
    final jam = widget.tugas['jam'] ?? '-';
    final detail = widget.tugas['detail'] ?? '-';
    final price = widget.tugas['price'] ?? '-';

    final String fotoPath = (widget.tugas['fotoPath'] ?? '').toString().trim();

    // Kategori Pekerjaan & Tipe Rekrutmen
    final String kategoriPekerjaan = widget.tugas['kategoriPekerjaan']?.toString() ?? 'Umum';
    final String tipeRekrutmen = widget.tugas['tipeRekrutmen']?.toString() ?? 'Bebas';
    final bool isVerifikasi = tipeRekrutmen == 'Verifikasi';
    final bool isPersyarikatan = kategoriPekerjaan == 'Persyarikatan';

    // Kuota pekerja
    final int kuota = (widget.tugas['kuotaPekerja'] as num?)?.toInt() ?? 1;
    final accepted = DbHelper.parseAcceptedWorkers(
      widget.tugas['acceptedWorkers'],
      fallbackWorkerName: widget.tugas['workerName'],
      fallbackWorkerPhone: widget.tugas['workerPhone'],
      fallbackWorkerKtam: widget.tugas['workerKtam'],
    );
    final int filled = accepted.length;
    final int remaining = kuota - filled;
    final bool isQuotaFull = filled >= kuota;

    final myPhone = widget.currentUserData?['phone']?.toString() ?? '';
    final normMyPhone = DbHelper.normalizePhone(myPhone);
    final bool alreadyAccepted = normMyPhone.isNotEmpty &&
        accepted.any((w) => DbHelper.normalizePhone(w['phone'] ?? '') == normMyPhone);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Detail Tugas',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '⚡ Lokasi jemput berjarak 3 km dari lokasi anda ❗',
              style: TextStyle(color: Colors.orange, fontSize: 12),
            ),
            const SizedBox(height: 20),

            // Foto Pekerjaan
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: fotoPath.isNotEmpty
                    ? AppImage(
                        path: fotoPath,
                        width: double.infinity,
                        height: 180,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        height: 120,
                        width: 150,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.image_not_supported_rounded, size: 40, color: Colors.grey),
                            SizedBox(height: 6),
                            Text('Tidak ada foto', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                kategori.isNotEmpty ? '$title • $kategori' : title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Card Informasi Pemberi Kerja
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFED7AA)),
              ),
              child: Builder(builder: (context) {
                final bool isClientMuhammadiyah = (widget.tugas['employerKtam']?.toString().isNotEmpty ?? false) ||
                    DbHelper().isUserMuhammadiyahByNameOrPhone(name: client, phone: employerPhone);

                return Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: const Color(0xFFEA580C),
                      child: Text(
                        (client.isNotEmpty ? client[0] : 'P').toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Pemberi Kerja', style: TextStyle(fontSize: 11, color: Color(0xFF9A3412))),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  client,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B)),
                                ),
                              ),
                              if (isClientMuhammadiyah) ...[
                                const SizedBox(width: 6),
                                const MuhammadiyahBadge(isCompact: true),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ChatDetailPage(
                              currentUserData: widget.currentUserData,
                              contactName: client,
                              contactPhone: employerPhone,
                              tugas: widget.tugas,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.chat_bubble_outline, size: 14),
                      label: const Text('Chat', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFEA580C),
                        side: const BorderSide(color: Color(0xFFEA580C)),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                  ],
                );
              }),
            ),
            const SizedBox(height: 16),

            // Card Pengaturan Kategori & Tipe Rekrutmen
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  // Kategori Pekerjaan Chip
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: isPersyarikatan ? const Color(0xFFECFDF5) : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isPersyarikatan ? const Color(0xFF6EE7B7) : const Color(0xFFBFDBFE),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isPersyarikatan ? Icons.wb_sunny_rounded : Icons.public_rounded,
                            size: 16,
                            color: isPersyarikatan ? const Color(0xFF047857) : const Color(0xFF2563EB),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Kategori', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
                                Text(
                                  kategoriPekerjaan,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: isPersyarikatan ? const Color(0xFF047857) : const Color(0xFF1D4ED8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Tipe Rekrutmen Chip
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: isVerifikasi ? const Color(0xFFFFF7ED) : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isVerifikasi ? const Color(0xFFFED7AA) : const Color(0xFFBFDBFE),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isVerifikasi ? Icons.how_to_reg_rounded : Icons.flash_on_rounded,
                            size: 16,
                            color: isVerifikasi ? const Color(0xFFEA580C) : const Color(0xFF2563EB),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Rekrutmen', style: TextStyle(fontSize: 9.5, color: Color(0xFF64748B))),
                                Text(
                                  isVerifikasi ? 'Verifikasi' : 'Bebas',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                    color: isVerifikasi ? const Color(0xFFEA580C) : const Color(0xFF1D4ED8),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Banner jika Persyarikatan (Pekerjaan resmi Instansi Muhammadiyah)
            if (isPersyarikatan)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF6EE7B7)),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.workspace_premium_rounded, color: Color(0xFF047857), size: 22),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pekerjaan Instansi Muhammadiyah • Prioritas Utama',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: Color(0xFF064E3B),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Pekerjaan resmi dari instansi/amal usaha milik Muhammadiyah. Terbuka untuk seluruh mitra pelamar.',
                            style: TextStyle(fontSize: 11.5, color: Color(0xFF047857), height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  if (lokasiTujuan.isNotEmpty && lokasiTujuan != '-') ...[
                    _buildTimelineItem(
                      'Lokasi Jemput',
                      lokasiAwal,
                      isLast: false,
                    ),
                    _buildTimelineItem(
                      'Lokasi Tujuan',
                      lokasiTujuan,
                      isLast: true,
                    ),
                  ] else ...[
                    _buildTimelineItem(
                      'Lokasi Pekerjaan',
                      lokasiAwal,
                      isLast: true,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildDetailBox('Jadwal Pelaksanaan', '$tanggal • $jam', icon: Icons.calendar_today_rounded, iconColor: const Color(0xFF2563EB)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FA),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.description_rounded, size: 16, color: Color(0xFF64748B)),
                      SizedBox(width: 8),
                      Text(
                        'Detail Order',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    detail,
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Box Rincian Upah & Pajak Aplikasi
            Builder(builder: (context) {
              final bool hasKtam = (widget.currentUserData?['ktamPhotoPath']?.toString().isNotEmpty ?? false) ||
                  DbHelper().isUserMuhammadiyahByNameOrPhone(
                    name: widget.currentUserData?['name'],
                    phone: widget.currentUserData?['phone'],
                  );
              final int upahVal = int.tryParse(price.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
              final double taxRate = hasKtam ? 0.05 : 0.10;
              final int taxAmount = (upahVal * taxRate).round();
              final int netEarnings = upahVal - taxAmount;

              String format(int val) {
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
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: hasKtam ? const Color(0xFF86EFAC) : const Color(0xFFE2E8F0),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: hasKtam
                          ? const Color(0xFF16A34A).withValues(alpha: 0.06)
                          : const Color(0xFF0F172A).withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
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
                          child: const Icon(Icons.receipt_long_rounded, color: Color(0xFF16A34A), size: 18),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Rincian Upah & Pajak Aplikasi',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13.5,
                              color: Color(0xFF0F172A),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: hasKtam ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: hasKtam ? const Color(0xFF6EE7B7) : const Color(0xFFCBD5E1),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            hasKtam ? 'Pajak KTAM 5%' : 'Pajak Umum 10%',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: hasKtam ? const Color(0xFF047857) : const Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Upah Pekerjaan (Bruto)', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        Text(price, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Text('Potongan Pajak Aplikasi ', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                              Text(
                                hasKtam ? '(5%)' : '(10%)',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: hasKtam ? const Color(0xFF16A34A) : const Color(0xFFEA580C),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '- ${format(taxAmount)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: hasKtam ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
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
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Estimasi Bersih Diterima',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            ),
                            Text(
                              'Masuk ke Saldo JasaMu Anda',
                              style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                            ),
                          ],
                        ),
                        Text(
                          format(netEarnings),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Banner Info KTAM
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: hasKtam ? const Color(0xFFF0FDF4) : const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: hasKtam ? const Color(0xFFBBF7D0) : const Color(0xFFFDE68A),
                          width: 0.8,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            hasKtam ? Icons.verified_user_rounded : Icons.info_outline_rounded,
                            size: 15,
                            color: hasKtam ? const Color(0xFF16A34A) : const Color(0xFFD97706),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              hasKtam
                                  ? 'Diskon KTAM Aktif: Potongan pajak aplikasi hanya 5% (Hemat 50% untuk Anggota Muhammadiyah).'
                                  : 'Unggah KTAM di Pengaturan Akun untuk menikmati potongan biaya aplikasi hanya 5%!',
                              style: TextStyle(
                                fontSize: 10.5,
                                height: 1.3,
                                color: hasKtam ? const Color(0xFF15803D) : const Color(0xFF92400E),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 16),
            _buildDetailBox(
              'Kebutuhan Pekerja',
              kuota > 1
                  ? '$kuota orang ($filled terisi, sisa $remaining lowongan)'
                  : '1 orang ${filled >= 1 ? "(Sudah terisi)" : "(Tersedia)"}',
              icon: Icons.group_rounded,
              iconColor: const Color(0xFF2563EB),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: alreadyAccepted
                  ? ElevatedButton.icon(
                      onPressed: null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFECFDF5),
                        disabledBackgroundColor: const Color(0xFFECFDF5),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_rounded, color: Color(0xFF047857), size: 20),
                      label: const Text(
                        'Anda Sudah Terdaftar Dalam Pekerjaan Ini',
                        style: TextStyle(
                          color: Color(0xFF047857),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : isQuotaFull
                      ? ElevatedButton.icon(
                          onPressed: null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey.shade200,
                            disabledBackgroundColor: Colors.grey.shade200,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.lock_rounded, color: Colors.grey, size: 18),
                          label: Text(
                            'Kuota Pekerja Sudah Terpenuhi ($kuota/$kuota)',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      : isVerifikasi
                          ? ElevatedButton.icon(
                              onPressed: (_hasApplied || _isSubmitting)
                                  ? null
                                  : _handleAjukanDiri,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEA580C),
                                disabledBackgroundColor: _hasApplied
                                    ? const Color(0xFFECFDF5)
                                    : Colors.grey.shade300,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              icon: _isSubmitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Icon(
                                      _hasApplied
                                          ? Icons.check_circle_rounded
                                          : Icons.how_to_reg_rounded,
                                      color: _hasApplied
                                          ? const Color(0xFF047857)
                                          : Colors.white,
                                      size: 20,
                                    ),
                              label: Text(
                                _isSubmitting
                                    ? 'Mengirim Lamaran...'
                                    : _hasApplied
                                        ? 'Lamaran Terkirim (Menunggu Seleksi)'
                                        : 'Ajukan Diri Sebagai Pekerja',
                                style: TextStyle(
                                  color: _hasApplied
                                      ? const Color(0xFF047857)
                                      : Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            )
                          : ElevatedButton(
                              onPressed: () {
                                widget.onAmbil();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Pekerjaan Diambil!')),
                                );
                                Navigator.pop(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                kuota > 1
                                    ? 'Ambil Pekerjaan (Sisa $remaining Kuota)'
                                    : 'Ambil Pekerjaan',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(
    String title,
    String subtitle, {
    required bool isLast,
  }) {
    final Color iconColor = isLast ? const Color(0xFFEA580C) : const Color(0xFF2563EB);
    final IconData icon = isLast ? Icons.location_on_rounded : Icons.trip_origin_rounded;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 16),
            ),
            if (!isLast)
              Container(
                height: 24,
                width: 2,
                margin: const EdgeInsets.symmetric(vertical: 2),
                color: const Color(0xFFCBD5E1),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF0F172A)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailBox(
    String label,
    String value, {
    bool valueIsBold = false,
    IconData? icon,
    Color? iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: iconColor ?? const Color(0xFF64748B)),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF475569)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: valueIsBold ? FontWeight.w800 : FontWeight.w600,
                color: valueIsBold ? const Color(0xFF1E40AF) : const Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
