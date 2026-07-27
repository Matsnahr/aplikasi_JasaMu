import 'package:flutter/material.dart';
import 'auth/welcome_page.dart';
import 'pengaturan_akun_page.dart';
import '../widgets/app_image.dart';
import '../database/db_helper.dart';

class ProfilPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final bool isMitraMode;
  final VoidCallback onToggleMode;
  final int saldo;
  final Function(Map<String, dynamic>)? onUserUpdated;

  const ProfilPage({
    super.key,
    required this.userData,
    required this.isMitraMode,
    required this.onToggleMode,
    required this.saldo,
    this.onUserUpdated,
  });

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  static const Color _blue = Color(0xFF2563EB);
  static const Color _blueDark = Color(0xFF0F172A);
  static const Color _orange = Color(0xFFEA580C);
  static const Color _orangeDark = Color(0xFF7C2D12);

  Color get _primary => widget.isMitraMode ? _orange : _blue;
  Color get _primaryLight => widget.isMitraMode ? const Color(0xFFFFF7ED) : const Color(0xFFEFF6FF);

  late Map<String, dynamic> _localUserData;
  double? _avgRating;
  List<Map<String, dynamic>> _userRatings = [];

  @override
  void initState() {
    super.initState();
    _localUserData = Map<String, dynamic>.from(widget.userData);
    _loadRatings();
  }

  @override
  void didUpdateWidget(ProfilPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userData != widget.userData) {
      setState(() {
        _localUserData = Map<String, dynamic>.from(widget.userData);
      });
      _loadRatings();
    }
  }

  Future<void> _loadRatings() async {
    final phone = _localUserData['phone']?.toString() ?? '';
    final normPhone = DbHelper.normalizePhone(phone);
    if (normPhone.isEmpty) return;

    final avg = await DbHelper().getAverageRating(normPhone);
    final ratings = await DbHelper().getRatings(normPhone);

    if (mounted) {
      setState(() {
        _avgRating = avg;
        _userRatings = ratings;
      });
    }
  }

  void _navigateToPengaturanAkun() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PengaturanAkunPage(
          userData: _localUserData,
          onUserUpdated: (updated) {
            setState(() => _localUserData = Map<String, dynamic>.from(updated));
            widget.onUserUpdated?.call(updated);
          },
        ),
      ),
    );
  }

  String formatRupiah(int amount) {
    String s = amount.toString();
    String result = '';
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) result = '.$result';
      result = s[i] + result;
      count++;
    }
    return 'Rp $result';
  }

  @override
  Widget build(BuildContext context) {
    String name = _localUserData['name'] ?? 'Pengguna JasaMu';
    String email = _localUserData['email'] ?? '';
    String phone = _localUserData['phone'] ?? '-';
    String initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
    String? fotoProfile = _localUserData['fotoProfile']?.toString();
    bool hasFoto = fotoProfile != null && fotoProfile.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // Header dengan Dynamic Gradient & Profile Card
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 230,
                  width: double.infinity,
                  padding: const EdgeInsets.only(top: 56, left: 24, right: 24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: widget.isMitraMode
                          ? [_orangeDark, _orange, const Color(0xFFF97316)]
                          : [_blueDark, const Color(0xFF1E40AF), _blue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(36),
                      bottomRight: Radius.circular(36),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Profil Saya',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  widget.isMitraMode ? Icons.business_center_rounded : Icons.person_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  widget.isMitraMode ? 'Mode Pemberi Kerja' : 'Mode Pekerja',
                                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Card User Info
                Positioned(
                  top: 115,
                  left: 20,
                  right: 20,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F172A).withValues(alpha: 0.08),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: _navigateToPengaturanAkun,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: _primary.withValues(alpha: 0.2), width: 3),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.1),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: ClipOval(
                                  child: hasFoto
                                      ? AppImage(
                                          path: fotoProfile.toString(),
                                          width: 64,
                                          height: 64,
                                          fit: BoxFit.cover,
                                        )
                                      : CircleAvatar(
                                          radius: 32,
                                          backgroundColor: _primaryLight,
                                          child: Text(
                                            initial,
                                            style: TextStyle(color: _primary, fontSize: 26, fontWeight: FontWeight.w800),
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    email.isNotEmpty ? email : phone,
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF3C7),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.star_rounded, size: 13, color: Color(0xFFD97706)),
                                            const SizedBox(width: 3),
                                            Text(
                                              _avgRating != null
                                                  ? '${_avgRating!.toStringAsFixed(1)} (${_userRatings.length})'
                                                  : 'Baru',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFFB45309),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F5F9),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          phone,
                                          style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            // Edit icon shortcut
                            IconButton(
                              onPressed: _navigateToPengaturanAkun,
                              icon: const Icon(Icons.edit_outlined, color: Color(0xFF94A3B8), size: 20),
                              tooltip: 'Edit Profil',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 250),
              ],
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  // Mode Switcher Banner (Interactive)
                  InkWell(
                    onTap: widget.onToggleMode,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: widget.isMitraMode
                              ? [const Color(0xFF2563EB), const Color(0xFF1E40AF)]
                              : [const Color(0xFFEA580C), const Color(0xFF9A3412)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: (widget.isMitraMode ? const Color(0xFF2563EB) : const Color(0xFFEA580C)).withValues(alpha: 0.3),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  widget.isMitraMode ? Icons.search_rounded : Icons.add_task_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.isMitraMode ? 'Beralih ke Mode Pekerja' : 'Beralih ke Pemberi Kerja',
                                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.isMitraMode ? 'Cari & ambil pekerjaan jasa' : 'Buat & posting pekerjaan baru',
                                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const Icon(Icons.swap_horiz_rounded, color: Colors.white, size: 24),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Balance Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFF1F5F9)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Saldo Akun JasaMu', style: TextStyle(color: Color(0xFF64748B), fontSize: 13, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            Text(
                              formatRupiah(widget.saldo),
                              style: const TextStyle(color: Color(0xFF0F172A), fontSize: 24, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _primaryLight,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(Icons.account_balance_wallet_rounded, color: _primary, size: 24),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Section Rating & Ulasan Pekerja
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Penilaian & Ulasan Pekerja',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                      ),
                      if (_avgRating != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3C7),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star_rounded, size: 14, color: Color(0xFFD97706)),
                              const SizedBox(width: 4),
                              Text(
                                '${_avgRating!.toStringAsFixed(1)} / 5.0 (${_userRatings.length})',
                                style: const TextStyle(color: Color(0xFFB45309), fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFF1F5F9)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: _userRatings.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Column(
                              children: const [
                                Icon(Icons.rate_review_outlined, color: Color(0xFF94A3B8), size: 32),
                                SizedBox(height: 8),
                                Text(
                                  'Belum Ada Ulasan',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF475569)),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Penilaian dari pemberi kerja akan muncul di sini setelah pekerjaan selesai.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            children: _userRatings.map((r) {
                              final int rVal = (r['rating'] as int?) ?? 5;
                              final String comment = r['comment'] ?? '';
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: List.generate(5, (starIdx) {
                                              return Icon(
                                                starIdx < rVal ? Icons.star_rounded : Icons.star_outline_rounded,
                                                size: 16,
                                                color: starIdx < rVal ? Colors.amber : Colors.grey.shade300,
                                              );
                                            }),
                                          ),
                                          Text(
                                            r['timestamp'] != null
                                                ? r['timestamp'].toString().substring(0, 10)
                                                : '',
                                            style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                                          ),
                                        ],
                                      ),
                                      if (comment.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          '"$comment"',
                                          style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: Color(0xFF334155)),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ),

                  const SizedBox(height: 24),

                  // Section Title
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Pengaturan & Informasi Akun',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Menu List Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFF1F5F9)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _buildMenuItem(
                          context,
                          Icons.person_outline_rounded,
                          'Pengaturan Akun',
                          'Ubah nama, nomor, email & foto profil',
                          onTap: _navigateToPengaturanAkun,
                        ),
                        const Divider(height: 1, indent: 64, color: Color(0xFFF1F5F9)),
                        _buildMenuItem(context, Icons.payment_rounded, 'Pembayaran & Rekening', 'Metode penarikan & saldo'),
                        const Divider(height: 1, indent: 64, color: Color(0xFFF1F5F9)),
                        _buildMenuItem(context, Icons.security_rounded, 'Keamanan & Privasi', 'Verifikasi & perlindungan akun'),
                        const Divider(height: 1, indent: 64, color: Color(0xFFF1F5F9)),
                        _buildMenuItem(context, Icons.help_outline_rounded, 'Pusat Bantuan', 'FAQ & Layanan Pelanggan 24/7'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // Tombol Logout
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const WelcomePage()),
                          (route) => false,
                        );
                      },
                      icon: const Icon(Icons.logout_rounded, color: Color(0xFFDC2626), size: 20),
                      label: const Text(
                        'Keluar dari Akun',
                        style: TextStyle(color: Color(0xFFDC2626), fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFFFEF2F2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle, {
    VoidCallback? onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: const Color(0xFF2563EB), size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: Color(0xFF0F172A)),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8), size: 20),
      onTap: onTap ?? () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$title dibuka'),
            duration: const Duration(seconds: 1),
            backgroundColor: const Color(0xFF2563EB),
          ),
        );
      },
    );
  }
}
