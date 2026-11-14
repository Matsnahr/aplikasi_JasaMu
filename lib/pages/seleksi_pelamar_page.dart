import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../widgets/muhammadiyah_badge.dart';

/// Halaman Seleksi Pelamar untuk tugas bertipe Verifikasi.
/// Menampilkan daftar mitra yang sudah mengajukan diri.
/// Pemberi kerja bisa memilih pelamar berdasarkan rating & pengalaman.
class SeleksiPelamarPage extends StatefulWidget {
  final Map<String, dynamic> tugas;
  final String employerPhone;
  /// Callback dipanggil setelah pemberi kerja memilih pekerja.
  final VoidCallback? onPelamarDipilih;

  const SeleksiPelamarPage({
    super.key,
    required this.tugas,
    required this.employerPhone,
    this.onPelamarDipilih,
  });

  @override
  State<SeleksiPelamarPage> createState() => _SeleksiPelamarPageState();
}

class _SeleksiPelamarPageState extends State<SeleksiPelamarPage> {
  static const Color _orange = Color(0xFFEA580C);
  static const Color _green = Color(0xFF047857);

  List<Map<String, dynamic>> _pelamar = [];
  List<Map<String, dynamic>> _acceptedWorkers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _acceptedWorkers = DbHelper.parseAcceptedWorkers(
      widget.tugas['acceptedWorkers'],
      fallbackWorkerName: widget.tugas['workerName'],
      fallbackWorkerPhone: widget.tugas['workerPhone'],
      fallbackWorkerKtam: widget.tugas['workerKtam'],
    );
    _loadPelamar();
  }

  Future<void> _loadPelamar() async {
    final taskId = widget.tugas['id']?.toString() ?? '';
    final list = await DbHelper().getApplicantsForTask(taskId);

    // Enrich dengan rating rata-rata dan total pekerjaan yang sudah diselesaikan
    final enriched = <Map<String, dynamic>>[];
    for (final p in list) {
      final phone = p['phone']?.toString() ?? '';
      final name = p['name']?.toString() ?? '';
      final avgRating = await DbHelper().getAverageRating(phone, workerName: name);
      final completedJobs = await DbHelper().getCompletedTaskCount(phone, workerName: name);
      enriched.add({
        ...p,
        'avgRating': avgRating,
        'completedJobs': completedJobs,
      });
    }

    if (mounted) {
      setState(() {
        _pelamar = enriched;
        _isLoading = false;
      });
    }
  }

  Future<void> _pilihPelamar(Map<String, dynamic> pelamar) async {
    final phone = pelamar['phone']?.toString() ?? '';
    final name = pelamar['name']?.toString() ?? '';
    final taskId = widget.tugas['id']?.toString() ?? '';
    final taskTitle = widget.tugas['title']?.toString() ?? 'Pekerjaan';
    final int kuota = (widget.tugas['kuotaPekerja'] as num?)?.toInt() ?? 1;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Pilih Pekerja',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Konfirmasi memilih $name sebagai pekerja untuk:'),
            const SizedBox(height: 6),
            Text(
              '"$taskTitle"',
              style: const TextStyle(fontWeight: FontWeight.bold, color: _orange),
            ),
            const SizedBox(height: 10),
            Text(
              'Kuota saat ini: ${_acceptedWorkers.length + 1} dari $kuota orang',
              style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: _orange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Pilih', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await DbHelper().acceptApplicant(taskId, phone);

    // Update state local acceptedWorkers
    setState(() {
      final exists = _acceptedWorkers.any(
        (w) => DbHelper.normalizePhone(w['phone'] ?? '') == DbHelper.normalizePhone(phone),
      );
      if (!exists) {
        _acceptedWorkers.add({
          'name': name,
          'phone': phone,
          'ktam': pelamar['ktam'] ?? '',
          'acceptedAt': DateTime.now().toIso8601String(),
        });
      }
    });

    // Notifikasi ke pekerja terpilih
    if (phone.isNotEmpty) {
      await DbHelper().addNotification(
        targetPhone: phone,
        title: 'Anda Dipilih sebagai Pekerja!',
        body: 'Pemberi kerja telah memilih Anda untuk pekerjaan "$taskTitle". Segera mulai pekerjaan.',
        type: 'dipilih',
        taskId: taskId,
      );
    }

    final bool isFull = _acceptedWorkers.length >= kuota;

    // Jika kuota sudah penuh, beri tahu pelamar lain yang tidak terpilih
    if (isFull) {
      final acceptedPhones = _acceptedWorkers.map((w) => DbHelper.normalizePhone(w['phone'] ?? '')).toSet();
      for (final p in _pelamar) {
        final pPhone = p['phone']?.toString() ?? '';
        if (!acceptedPhones.contains(DbHelper.normalizePhone(pPhone)) && pPhone.isNotEmpty) {
          await DbHelper().addNotification(
            targetPhone: pPhone,
            title: 'Kuota Lowongan Terpenuhi',
            body: 'Maaf, kuota pekerja untuk "$taskTitle" telah terpenuhi.',
            type: 'ditolak',
            taskId: taskId,
          );
        }
      }
    }

    widget.onPelamarDipilih?.call();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFull
                ? '$name terpilih! Semua kuota ($kuota orang) telah terpenuhi.'
                : '$name berhasil dipilih! Sisa ${kuota - _acceptedWorkers.length} lowongan.',
          ),
          backgroundColor: _green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskTitle = widget.tugas['title']?.toString() ?? 'Pekerjaan';
    final kategoriPekerjaan = widget.tugas['kategoriPekerjaan']?.toString() ?? 'Umum';
    final int kuota = (widget.tugas['kuotaPekerja'] as num?)?.toInt() ?? 1;
    final int remaining = kuota - _acceptedWorkers.length;
    final bool isQuotaFull = remaining <= 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Seleksi Pelamar',
              style: TextStyle(
                color: Color(0xFF1E293B),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              taskTitle,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pelamar.isEmpty
              ? _buildEmptyState()
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Banner Kuota Lowongan Pekerja
                    Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: isQuotaFull ? const Color(0xFFECFDF5) : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isQuotaFull ? const Color(0xFF6EE7B7) : const Color(0xFFBFDBFE),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isQuotaFull
                                  ? const Color(0xFF047857).withValues(alpha: 0.1)
                                  : const Color(0xFF2563EB).withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isQuotaFull ? Icons.check_circle_rounded : Icons.group_rounded,
                              color: isQuotaFull ? const Color(0xFF047857) : const Color(0xFF2563EB),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kebutuhan: $kuota Pekerja',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isQuotaFull
                                      ? 'Semua kuota (${_acceptedWorkers.length}/$kuota orang) telah terpenuhi!'
                                      : '${_acceptedWorkers.length} terpilih, sisa $remaining lowongan terbuka',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: isQuotaFull ? const Color(0xFF047857) : const Color(0xFF1E40AF),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Header info
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFED7AA)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded, color: _orange, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${_pelamar.length} mitra mengajukan diri. Pilih pekerja terbaik berdasarkan rating bintang ⭐ & pengalaman.',
                              style: const TextStyle(fontSize: 11.5, color: Color(0xFF7C2D12)),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Badge persyarikatan info jika relevan
                    if (kategoriPekerjaan == 'Persyarikatan')
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF6EE7B7)),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.workspace_premium_rounded, color: Color(0xFF047857), size: 18),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Pekerjaan Resmi Instansi Muhammadiyah (Prioritas Teratas)',
                                style: TextStyle(fontSize: 11.5, color: Color(0xFF064E3B), fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),

                    ..._pelamar.map((p) => _buildPelamarCard(p, isQuotaFull)),
                    const SizedBox(height: 40),
                  ],
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF7ED),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.people_outline_rounded,
                size: 56,
                color: _orange,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Belum Ada Pelamar',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Belum ada mitra yang mengajukan diri untuk pekerjaan ini. Tunggu sebentar.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B), height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPelamarCard(Map<String, dynamic> pelamar, bool isQuotaFull) {
    final name = pelamar['name']?.toString() ?? 'Mitra';
    final phone = pelamar['phone']?.toString() ?? '';
    final ktam = pelamar['ktam']?.toString() ?? '';
    final double avgRating = (pelamar['avgRating'] as num?)?.toDouble() ?? 0.0;
    final int jumlahSelesai = (pelamar['completedJobs'] as num?)?.toInt() ?? 0;
    final bool hasMuhammadiyahBadge = ktam.isNotEmpty;
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : 'M';

    final bool isAlreadyAccepted = _acceptedWorkers.any(
      (w) => DbHelper.normalizePhone(w['phone'] ?? '') == DbHelper.normalizePhone(phone),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isAlreadyAccepted
              ? const Color(0xFF10B981)
              : const Color(0xFFF1F5F9),
          width: isAlreadyAccepted ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: isAlreadyAccepted
                ? const Color(0xFF047857).withValues(alpha: 0.08)
                : const Color(0xFF0F172A).withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Baris atas: avatar + info
            Row(
              children: [
                // Avatar
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: isAlreadyAccepted
                          ? const Color(0xFFECFDF5)
                          : const Color(0xFF2563EB).withValues(alpha: 0.1),
                      child: Text(
                        initial,
                        style: TextStyle(
                          color: isAlreadyAccepted ? const Color(0xFF047857) : const Color(0xFF2563EB),
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    if (hasMuhammadiyahBadge)
                      Positioned(
                        bottom: -4,
                        right: -6,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.wb_sunny_rounded,
                            color: Color(0xFF047857),
                            size: 14,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 14),
                // Nama + badge
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                          if (hasMuhammadiyahBadge) ...const [
                            SizedBox(width: 6),
                            MuhammadiyahBadge(isCompact: true),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            phone,
                            style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                          ),
                          if (isAlreadyAccepted) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(color: const Color(0xFF6EE7B7)),
                              ),
                              child: const Text(
                                '✓ Terpilih',
                                style: TextStyle(
                                  color: Color(0xFF047857),
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Stats: rating & pekerjaan selesai
            Row(
              children: [
                _buildStatChip(
                  icon: Icons.star_rounded,
                  iconColor: const Color(0xFFF59E0B),
                  label: avgRating > 0
                      ? avgRating.toStringAsFixed(1)
                      : 'Belum ada rating',
                  bg: const Color(0xFFFFFBEB),
                ),
                const SizedBox(width: 8),
                _buildStatChip(
                  icon: Icons.check_circle_rounded,
                  iconColor: const Color(0xFF16A34A),
                  label: '$jumlahSelesai pekerjaan selesai',
                  bg: const Color(0xFFF0FDF4),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Tombol pilih
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (isAlreadyAccepted || isQuotaFull)
                    ? null
                    : () => _pilihPelamar(pelamar),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isAlreadyAccepted
                      ? const Color(0xFFECFDF5)
                      : (isQuotaFull ? Colors.grey.shade300 : _orange),
                  disabledBackgroundColor: isAlreadyAccepted
                      ? const Color(0xFFECFDF5)
                      : Colors.grey.shade200,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                icon: Icon(
                  isAlreadyAccepted
                      ? Icons.check_circle_rounded
                      : (isQuotaFull ? Icons.lock_rounded : Icons.how_to_reg_rounded),
                  size: 18,
                  color: isAlreadyAccepted
                      ? const Color(0xFF047857)
                      : (isQuotaFull ? Colors.grey : Colors.white),
                ),
                label: Text(
                  isAlreadyAccepted
                      ? 'Sudah Dipilih Sebagai Pekerja'
                      : (isQuotaFull ? 'Kuota Sudah Penuh' : 'Pilih Pekerja Ini'),
                  style: TextStyle(
                    color: isAlreadyAccepted
                        ? const Color(0xFF047857)
                        : (isQuotaFull ? Colors.grey : Colors.white),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required Color iconColor,
    required String label,
    required Color bg,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
          ),
        ],
      ),
    );
  }
}

