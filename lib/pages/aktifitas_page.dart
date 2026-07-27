import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../database/db_helper.dart';
import '../widgets/app_image.dart';
import '../widgets/rating_dialog.dart';

class AktifitasPage extends StatefulWidget {
  final Map<String, dynamic>? userData;
  final List<Map<String, dynamic>> aktivitasList;
  final int saldo;
  final Function(int, {String? proofPhotoPath}) onSelesaikan;

  const AktifitasPage({
    super.key,
    this.userData,
    required this.aktivitasList,
    required this.saldo,
    required this.onSelesaikan,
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
                      // Pilih foto berbeda
                      showModalBottomSheet(
                        context: context,
                        builder: (ctx2) => Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: const Icon(Icons.camera_alt_rounded, color: Color(0xFF16A34A)),
                                title: const Text('Kamera'),
                                onTap: () { Navigator.pop(ctx2); pickPhoto(ImageSource.camera); },
                              ),
                              ListTile(
                                leading: const Icon(Icons.photo_library_rounded, color: Color(0xFF2563EB)),
                                title: const Text('Galeri'),
                                onTap: () { Navigator.pop(ctx2); pickPhoto(ImageSource.gallery); },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: const Center(
                      child: Text('Ganti foto', style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w600, fontSize: 13)),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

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
            _buildEmptyPlaceholder('Tidak ada pekerjaan dalam proses', Icons.hourglass_empty),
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
            _buildEmptyPlaceholder('Belum ada aktivitas selesai', Icons.check_circle_outline),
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

          // Card Total Penghasilan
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
                  children: const [
                    Icon(Icons.account_balance_wallet_rounded, color: Colors.white70, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Total Penghasilan',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white70),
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
                          Text(
                            counterpartName,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                            textAlign: TextAlign.end,
                          ),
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

                if (isProcess && role == 'Pemberi Kerja') ...[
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
                ],

                // Tombol Beri Rating untuk Pekerjaan yang Selesai (oleh Pemberi Kerja)
                if (status == 'Selesai' && (role == 'Pemberi Kerja' || role == 'Pekerja & Pemberi Kerja')) ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final taskId = tugas['id']?.toString() ?? '';
                        final taskTitle = tugas['title']?.toString() ?? 'Pekerjaan';
                        final wName = tugas['workerName']?.toString() ?? counterpartName;
                        final wPhone = tugas['workerPhone']?.toString() ?? '';
                        RatingDialog.show(
                          context,
                          taskId: taskId,
                          taskTitle: taskTitle,
                          workerName: wName,
                          workerPhone: wPhone,
                          onRatingSubmitted: () {
                            setState(() {});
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
            ),
          ),
        ],
      ),
    );
  }
}
