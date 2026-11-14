import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../database/db_helper.dart';
import '../widgets/app_image.dart';
import '../widgets/rating_dialog.dart';
import '../widgets/muhammadiyah_badge.dart';

class AktifitasPage extends StatefulWidget {
  final Map<String, dynamic>? userData;
  final List<Map<String, dynamic>> aktivitasList;
  final int saldo;
  final Function(int, {String? proofPhotoPath}) onSelesaikan;
  final Function(dynamic)? onHapusTugas;
  final Function(dynamic)? onBatalTugasPekerja;
  final VoidCallback? onRatingSubmitted;

  const AktifitasPage({
    super.key,
    this.userData,
    required this.aktivitasList,
    required this.saldo,
    required this.onSelesaikan,
    this.onHapusTugas,
    this.onBatalTugasPekerja,
    this.onRatingSubmitted,
  });

  @override
  State<AktifitasPage> createState() => _AktifitasPageState();
}

class _AktifitasPageState extends State<AktifitasPage> {
  final ImagePicker _picker = ImagePicker();

  /// Tentukan peran user pada tugas ini
  String _getUserRole(Map<String, dynamic> tugas) {
    final phone = widget.userData?['phone']?.toString() ?? '';
    final name = widget.userData?['name']?.toString() ?? '';
    final normPhone = DbHelper.normalizePhone(phone);

    final tWorkerPhone = DbHelper.normalizePhone(tugas['workerPhone']?.toString() ?? '');
    final tEmployerPhone = DbHelper.normalizePhone(tugas['employerPhone']?.toString() ?? '');
    final tWorkerName = (tugas['workerName'] ?? '').toString().trim();
    final tClient = (tugas['client'] ?? '').toString().trim();

    final isWorker = (normPhone.isNotEmpty && tWorkerPhone == normPhone) ||
                     (name.isNotEmpty && tWorkerName == name);
    final isClient = (normPhone.isNotEmpty && tEmployerPhone == normPhone) ||
                     (name.isNotEmpty && tClient == name);

    if (isWorker && isClient) return 'Pekerja & Pemberi Kerja';
    if (isWorker) return 'Pekerja';
    if (isClient) return 'Pemberi Kerja';
    return 'Terlibat';
  }

  String _getCounterpartName(Map<String, dynamic> tugas, String role) {
    if (role == 'Pekerja') return tugas['client'] ?? 'Pemberi Kerja';
    if (role == 'Pemberi Kerja') return tugas['workerName'] ?? 'Pekerja';
    return tugas['client'] ?? tugas['workerName'] ?? '-';
  }

  String _getCounterpartLabel(String role) {
    if (role == 'Pekerja') return 'Pemberi Kerja';
    if (role == 'Pemberi Kerja') return 'Pekerja';
    return 'Kontak';
  }

  /// Tampilkan dialog upload foto bukti sebelum menyelesaikan pekerjaan
  Future<void> _showProofPhotoDialog(int idx) async {
    String? proofFilePath;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          final tugas = widget.aktivitasList[idx];
          final String priceStr = (tugas['price'] ?? '0').toString().replaceAll(RegExp(r'[^0-9]'), '');
          final int upahVal = int.tryParse(priceStr) ?? 0;
          final bool hasKtam = (widget.userData?['ktamPhotoPath']?.toString().isNotEmpty ?? false) ||
              (tugas['workerKtam']?.toString().isNotEmpty ?? false) ||
              DbHelper().isUserMuhammadiyahByNameOrPhone(
                name: widget.userData?['name'],
                phone: widget.userData?['phone'],
              );
          final double taxRate = hasKtam ? 0.05 : 0.10;
          final int taxAmount = (upahVal * taxRate).round();
          final int netEarnings = upahVal - taxAmount;

          String formatRupiahLocal(int val) {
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

          Future<void> pickPhoto(ImageSource source) async {
            final nav = Navigator.of(context);
            final messenger = ScaffoldMessenger.of(context);
            try {
              final XFile? picked = await _picker.pickImage(
                source: source,
                imageQuality: 80,
                maxWidth: 1080,
              );
              if (picked != null) {
                setSheetState(() => proofFilePath = picked.path);
              }
            } catch (e) {
              if (mounted) {
                nav.pop();
                messenger.showSnackBar(
                  SnackBar(content: Text('Gagal mengambil foto: $e'), backgroundColor: Colors.redAccent),
                );
              }
            }
          }

          return Padding(
            padding: EdgeInsets.only(
              left: 24, right: 24, top: 24,
              bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF16A34A), size: 22),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Foto Bukti Selesai',
                            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Color(0xFF0F172A)),
                          ),
                          Text(
                            'Lampirkan foto sebagai bukti pekerjaan selesai',
                            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Area Preview Foto / Picker
                if (proofFilePath == null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => pickPhoto(ImageSource.camera),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 22),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFF86EFAC)),
                            ),
                            child: const Column(
                              children: [
                                Icon(Icons.camera_alt_rounded, size: 36, color: Color(0xFF16A34A)),
                                SizedBox(height: 8),
                                Text('Ambil Foto', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF16A34A))),
                                Text('Buka kamera', style: TextStyle(fontSize: 11, color: Color(0xFF166534))),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => pickPhoto(ImageSource.gallery),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 22),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFF93C5FD)),
                            ),
                            child: const Column(
                              children: [
                                Icon(Icons.photo_library_rounded, size: 36, color: Color(0xFF2563EB)),
                                SizedBox(height: 8),
                                Text('Pilih Galeri', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2563EB))),
                                Text('Dari galeri foto', style: TextStyle(fontSize: 11, color: Color(0xFF1D4ED8))),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // Preview foto
                  Stack(
                    children: [
                      Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF16A34A).withValues(alpha: 0.5), width: 2),
                        ),
                        child: AppImage(
                          path: proofFilePath!,
                          fit: BoxFit.cover,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      Positioned(
                        top: 8, right: 8,
                        child: GestureDetector(
                          onTap: () => setSheetState(() => proofFilePath = null),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                            child: const Icon(Icons.close_rounded, color: Colors.white, size: 16),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0, left: 0, right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(12),
                              bottomRight: Radius.circular(12),
                            ),
                          ),
                          child: const Text(
                            '✓  Foto bukti siap dikirim',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          builder: (ctx2) => Padding(
                            padding: const EdgeInsets.all(20),
                            child: Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(22),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTile(
                                    leading: const Icon(
                                      Icons.camera_alt_rounded,
                                      color: Color(0xFF16A34A),
                                    ),
                                    title: const Text('Kamera'),
                                    onTap: () {
                                      Navigator.pop(ctx2);
                                      pickPhoto(ImageSource.camera);
                                    },
                                  ),
                                  ListTile(
                                    leading: const Icon(
                                      Icons.photo_library_rounded,
                                      color: Color(0xFF2563EB),
                                    ),
                                    title: const Text('Galeri'),
                                    onTap: () {
                                      Navigator.pop(ctx2);
                                      pickPhoto(ImageSource.gallery);
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      child: const Center(
                        child: Text(
                          'Ganti foto',
                          style: TextStyle(
                            color: Color(0xFF2563EB),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                // Ringkasan Upah & Potongan Pajak Aplikasi
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Upah Pekerjaan (Kotor)', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                          Text(formatRupiahLocal(upahVal), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                const Text('Pajak Aplikasi ', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                                Text(
                                  hasKtam ? '(5% KTAM)' : '(10% Umum)',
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
                            '- ${formatRupiahLocal(taxAmount)}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: hasKtam ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(height: 1, thickness: 0.8, color: Color(0xFFE2E8F0)),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bersih Masuk ke Saldo',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                              ),
                              Text(
                                'Setelah potongan pajak aplikasi',
                                style: TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                              ),
                            ],
                          ),
                          Text(
                            formatRupiahLocal(netEarnings),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Tombol Aksi
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Batal', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          // Panggil callback selesaikan dengan foto bukti
                          widget.onSelesaikan(idx, proofPhotoPath: proofFilePath);
                        },
                        icon: const Icon(Icons.check_circle_rounded, size: 18),
                        label: Text(
                          proofFilePath != null ? 'Selesaikan & Kirim Bukti' : 'Selesaikan Tanpa Foto',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prosesList = widget.aktivitasList.asMap().entries.where((e) => e.value['status'] != 'Selesai').toList();
    final selesaiList = widget.aktivitasList.asMap().entries.where((e) => e.value['status'] == 'Selesai').toList();

    int totalPendapatan = 0;
    for (var task in selesaiList) {
      final role = _getUserRole(task.value);
      if (role == 'Pekerja' || role == 'Pekerja & Pemberi Kerja') {
        String priceStr = task.value['price'].toString().replaceAll(RegExp(r'[^0-9]'), '');
        totalPendapatan += int.tryParse(priceStr) ?? 0;
      }
    }

    final String userName = widget.userData?['name'] ?? 'Pengguna';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Riwayat Aktivitas',
              style: TextStyle(
                color: Color(0xFF1E293B),
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            Text(
              userName,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Saldo Card (Tersinkronisasi dengan Beranda)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.account_balance_wallet_rounded, size: 20, color: Color(0xFF2563EB)),
                    SizedBox(width: 8),
                    Text('Dompet JasaMu', style: TextStyle(color: Color(0xFF475569), fontSize: 13, fontWeight: FontWeight.w700)),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      formatRupiah(widget.saldo),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text('Aktif', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF16A34A))),
                    ),
                  ],
                ),
              ],
            ),
          ),

          _buildStatsRow(prosesList.length, selesaiList.length),
          const SizedBox(height: 20),

          // Dalam Proses
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Dalam Proses',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${prosesList.length}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (prosesList.isEmpty)
            _buildEmptyPlaceholder('Tidak ada pekerjaan dalam proses', Icons.schedule_rounded),
          ...prosesList.map((entry) {
            final idx = entry.key;
            final tugas = entry.value;
            final role = _getUserRole(tugas);
            return _buildHistoryCard(
              tugas: tugas,
              status: 'Proses',
              role: role,
              counterpartName: _getCounterpartName(tugas, role),
              counterpartLabel: _getCounterpartLabel(role),
              isProcess: true,
              onTapSelesai: role == 'Pekerja' || role == 'Pekerja & Pemberi Kerja'
                  ? () => _showProofPhotoDialog(idx)
                  : null,
            );
          }),

          const SizedBox(height: 24),

          // Selesai
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Selesai',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${selesaiList.length}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (selesaiList.isEmpty)
            _buildEmptyPlaceholder('Belum ada aktivitas selesai', Icons.check_circle_outline_rounded),
          ...selesaiList.map((entry) {
            final tugas = entry.value;
            final role = _getUserRole(tugas);
            return _buildHistoryCard(
              tugas: tugas,
              status: 'Selesai',
              role: role,
              counterpartName: _getCounterpartName(tugas, role),
              counterpartLabel: _getCounterpartLabel(role),
            );
          }),

          const SizedBox(height: 24),

          // Card Total Penghasilan & Ringkasan Saldo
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.payments_rounded, color: Colors.white70, size: 18),
                        SizedBox(width: 8),
                        Text(
                          'Total Pendapatan Tugas',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Saldo Akun: ${formatRupiah(widget.saldo)}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  formatRupiah(totalPendapatan),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Dari ${selesaiList.where((e) { final r = _getUserRole(e.value); return r == "Pekerja" || r == "Pekerja & Pemberi Kerja"; }).length} pekerjaan sebagai Pekerja',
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

  Widget _buildStatsRow(int prosesCount, int selesaiCount) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.pending_actions_rounded, color: Color(0xFF2563EB), size: 28),
                const SizedBox(height: 6),
                Text(
                  '$prosesCount',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
                const Text('Proses', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 28),
                const SizedBox(height: 6),
                Text(
                  '$selesaiCount',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
                const Text('Selesai', style: TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyPlaceholder(String text, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: const Color(0xFF94A3B8), size: 20),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildHistoryCard({
    required Map<String, dynamic> tugas,
    required String status,
    required String role,
    required String counterpartName,
    required String counterpartLabel,
    bool isProcess = false,
    VoidCallback? onTapSelesai,
  }) {
    final title = tugas['title'] ?? '';
    final kategori = tugas['kategori'] ?? 'Umum';
    final date = tugas['tanggal'] ?? '-';
    final jam = tugas['jam'] ?? '-';
    final price = tugas['price'] ?? '-';
    final fotoPath = tugas['fotoPath']?.toString() ?? '';

    final bool isWorkerRole = role == 'Pekerja' || role == 'Pekerja & Pemberi Kerja';
    final Color roleColor = isWorkerRole ? const Color(0xFF2563EB) : const Color(0xFFEA580C);
    final Color roleBg = isWorkerRole ? const Color(0xFFEFF6FF) : const Color(0xFFFFF7ED);
    final IconData roleIcon = isWorkerRole ? Icons.handyman_rounded : Icons.business_center_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isProcess ? roleColor.withValues(alpha: 0.3) : const Color(0xFFE2E8F0),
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
          // Foto pekerjaan (jika ada)
          if (fotoPath.isNotEmpty)
            AppImage(
              path: fotoPath,
              height: 140,
              width: double.infinity,
              fit: BoxFit.cover,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(15),
                topRight: Radius.circular(15),
              ),
            ),

          // Header: Title + Status
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: roleBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(roleIcon, color: roleColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1E293B)),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              kategori,
                              style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
                            ),
                          ),
                          const SizedBox(width: 6),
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
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isProcess ? const Color(0xFFEFF6FF) : const Color(0xFFF0FDF4),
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
          ),

          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Peran Anda',
                            style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: roleBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              role,
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: roleColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            counterpartLabel,
                            style: TextStyle(fontSize: 10, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Builder(builder: (context) {
                            final String counterpartPhone = role == 'Pekerja'
                                ? (tugas['employerPhone']?.toString() ?? '')
                                : (tugas['workerPhone']?.toString() ?? '');
                            final bool isCounterpartMuhammadiyah = (role == 'Pekerja'
                                    ? (tugas['employerKtam']?.toString().isNotEmpty ?? false)
                                    : (tugas['workerKtam']?.toString().isNotEmpty ?? false)) ||
                                DbHelper().isUserMuhammadiyahByNameOrPhone(name: counterpartName, phone: counterpartPhone);

                            return Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Flexible(
                                  child: Text(
                                    counterpartName,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                                    textAlign: TextAlign.end,
                                  ),
                                ),
                                if (isCounterpartMuhammadiyah) ...[
                                  const SizedBox(width: 4),
                                  const MuhammadiyahBadge(isCompact: true),
                                ],
                              ],
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 13, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 4),
                        Text(date, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                        const SizedBox(width: 12),
                        const Icon(Icons.access_time_rounded, size: 13, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 4),
                        Text(jam, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                      ],
                    ),
                    Text(
                      price,
                      style: TextStyle(
                        color: roleColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),

                // Tombol Selesaikan — buka dialog foto bukti
                if (isProcess && onTapSelesai != null) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onTapSelesai,
                      icon: const Icon(Icons.camera_alt_rounded, size: 18),
                      label: const Text('Selesaikan + Unggah Bukti', style: TextStyle(fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],

                // Tombol Batalkan Tugas untuk Pekerja
                if (isProcess && role == 'Pekerja') ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmBatalPekerja(tugas),
                      icon: const Icon(Icons.cancel_outlined, size: 16, color: Color(0xFFDC2626)),
                      label: const Text(
                        'Batalkan Tugas (Lepaskan Pekerjaan)',
                        style: TextStyle(
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFFECACA)),
                        backgroundColor: const Color(0xFFFEF2F2),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],

                if (isProcess && (role == 'Pemberi Kerja' || role == 'Pekerja & Pemberi Kerja')) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.info_outline_rounded, size: 14, color: Color(0xFFEA580C)),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Menunggu pekerja menyelesaikan tugas ini',
                            style: TextStyle(fontSize: 11, color: Color(0xFFEA580C)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmBatalPemberiKerja(tugas),
                      icon: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFDC2626)),
                      label: const Text(
                        'Batalkan / Hapus Pekerjaan Ini',
                        style: TextStyle(
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFFECACA)),
                        backgroundColor: const Color(0xFFFEF2F2),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],

                // Tampilan Rating untuk Pekerjaan yang Selesai
                if (status == 'Selesai') ...[
                  if (tugas['rating'] != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(12),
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
                                        size: 16,
                                        color: starIdx < rVal ? Colors.amber : Colors.grey.shade400,
                                      );
                                    }),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${tugas['rating']}.0',
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFFB45309)),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  role == 'Pekerja' ? 'Rating Diterima' : 'Rating Diberikan',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFB45309)),
                                ),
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
                    ),
                  ] else if (role == 'Pemberi Kerja' || role == 'Pekerja & Pemberi Kerja') ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final taskId = tugas['id']?.toString() ?? '';
                          final taskTitle = tugas['title']?.toString() ?? 'Pekerjaan';
                          String wName = tugas['workerName']?.toString() ?? counterpartName;
                          String wPhone = tugas['workerPhone']?.toString() ?? '';
                          if (wPhone.isEmpty) {
                            final accepted = DbHelper.parseAcceptedWorkers(tugas['acceptedWorkers']);
                            if (accepted.isNotEmpty) {
                              wPhone = accepted.map((w) => w['phone']).where((p) => p != null && p.toString().isNotEmpty).join(', ');
                            }
                          }
                          if (wName.isEmpty) wName = 'Pekerja';
                          RatingDialog.show(
                            context,
                            taskId: taskId,
                            taskTitle: taskTitle,
                            workerName: wName,
                            workerPhone: wPhone,
                            onRatingSubmitted: () {
                              setState(() {
                                tugas['rating'] = 5;
                              });
                              widget.onRatingSubmitted?.call();
                            },
                          );
                        },
                        icon: const Icon(Icons.star_rounded, size: 18, color: Color(0xFFD97706)),
                        label: const Text('Beri Rating Pekerja', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD97706))),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFFCD34D)),
                          backgroundColor: const Color(0xFFFEF3C7),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmBatalPekerja(Map<String, dynamic> tugas) {
    final title = tugas['title'] ?? 'Pekerjaan';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.cancel_outlined, color: Color(0xFFDC2626), size: 24),
            SizedBox(width: 8),
            Text(
              'Batalkan Tugas',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apakah Anda yakin ingin membatalkan pengerjaan tugas "$title"?',
              style: const TextStyle(fontSize: 14, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: const Text(
                'Tugas ini akan dilepaskan dan kembali dibuka untuk pekerja lain. Pemberi kerja akan menerima notifikasi pembatalan.',
                style: TextStyle(fontSize: 11, color: Color(0xFF991B1B)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Kembali',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.onBatalTugasPekerja?.call(tugas['id'] ?? tugas);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Anda telah membatalkan tugas "$title".'),
                  backgroundColor: const Color(0xFFDC2626),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Ya, Batalkan',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmBatalPemberiKerja(Map<String, dynamic> tugas) {
    final title = tugas['title'] ?? 'Pekerjaan';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.delete_forever_rounded, color: Color(0xFFDC2626), size: 24),
            SizedBox(width: 8),
            Text(
              'Batalkan & Hapus Tugas',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Apakah Anda yakin ingin membatalkan dan menghapus lowongan pekerjaan "$title"?',
              style: const TextStyle(fontSize: 14, color: Color(0xFF334155)),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: const Text(
                'Tugas akan dihapus dari aplikasi. Jika sudah ada pekerja yang mengambil, mereka akan menerima notifikasi pembatalan.',
                style: TextStyle(fontSize: 11, color: Color(0xFF991B1B)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Kembali',
              style: TextStyle(
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.onHapusTugas?.call(tugas['id'] ?? tugas);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Pekerjaan "$title" berhasil dibatalkan dan dihapus.',
                  ),
                  backgroundColor: const Color(0xFFDC2626),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Batalkan Pekerjaan',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
