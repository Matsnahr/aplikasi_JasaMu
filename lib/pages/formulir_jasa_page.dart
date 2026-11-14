import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../widgets/app_image.dart';
import '../widgets/location_autocomplete_field.dart';
import 'detail_posting_page.dart';

class FormulirJasaPage extends StatefulWidget {
  final void Function(Map<String, dynamic>)? onTaskAdded;
  final int saldo;

  const FormulirJasaPage({super.key, this.onTaskAdded, this.saldo = 0});

  @override
  State<FormulirJasaPage> createState() => _FormulirJasaPageState();
}

class _FormulirJasaPageState extends State<FormulirJasaPage> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedKategori;
  final TextEditingController _namaPekerjaanCtrl = TextEditingController();
  final TextEditingController _detailCtrl = TextEditingController();
  final TextEditingController _lokasiAwalCtrl = TextEditingController();
  final TextEditingController _lokasiTujuanCtrl = TextEditingController();
  final TextEditingController _upahCtrl = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _pickedImagePath;
  String _selectedMetode = 'Tunai';

  // State untuk fitur baru
  String _kategoriPekerjaan = 'Umum';    // 'Umum' atau 'Persyarikatan'
  String _tipeRekrutmen = 'Bebas';       // 'Bebas' atau 'Verifikasi'
  int _kuotaPekerja = 1;                 // Jumlah orang yang dibutuhkan (kuota)

  final ImagePicker _picker = ImagePicker();

  final List<String> _kategoris = [
    'Kebersihan & Kerapian',
    'Bantuan Tenaga & Angkut',
    'Kurir, Titip Beli & Antrean',
    'Tukang & Perbaikan Ringan',
    'Halaman & Lingkungan Luar',
    'Bantuan Digital & Elektronik Ringan',
    'Pekerjaan Serabutan & Acara',
    'Lainnya',
  ];

  static const Color _orange = Color(0xFFEA580C);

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

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (ctx, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: _orange),
          ),
          child: child!,
        );
      },
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (ctx, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: _orange),
          ),
          child: child!,
        );
      },
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1080,
      );
      if (picked != null) {
        setState(() => _pickedImagePath = picked.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil foto: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih Sumber Foto',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Lampirkan foto pekerjaan untuk memperjelas detail',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.camera);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFED7AA)),
                      ),
                      child: Column(
                        children: const [
                          Icon(
                            Icons.camera_alt_rounded,
                            size: 36,
                            color: _orange,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Kamera',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _orange,
                            ),
                          ),
                          Text(
                            'Ambil foto langsung',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF92400E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      _pickImage(ImageSource.gallery);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: Column(
                        children: const [
                          Icon(
                            Icons.photo_library_rounded,
                            size: 36,
                            color: Color(0xFF2563EB),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Galeri',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2563EB),
                            ),
                          ),
                          Text(
                            'Pilih dari galeri',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF1D4ED8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_pickedImagePath != null)
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() => _pickedImagePath = null);
                },
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.red,
                ),
                label: const Text(
                  'Hapus Foto',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  bool _isLokasiTujuanRequired() {
    return _selectedKategori == 'Bantuan Tenaga & Angkut' ||
        _selectedKategori == 'Kurir, Titip Beli & Antrean';
  }

  void _onSelanjutnya() {
    final bool butuhLokasiTujuan = _isLokasiTujuanRequired();
    if (_selectedKategori == null ||
        _namaPekerjaanCtrl.text.isEmpty ||
        _lokasiAwalCtrl.text.isEmpty ||
        (butuhLokasiTujuan && _lokasiTujuanCtrl.text.isEmpty) ||
        _upahCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap lengkapi semua field yang diperlukan'),
        ),
      );
      return;
    }

    final int upahVal =
        int.tryParse(_upahCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

    // Validasi kecukupan saldo jika memilih Saldo JasaMu
    if (_selectedMetode == 'Saldo JasaMu' && widget.saldo < upahVal) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Saldo JasaMu Anda (${formatRupiah(widget.saldo)}) tidak mencukupi untuk upah ini (${formatRupiah(upahVal)}). Silakan pilih Tunai atau isi saldo.',
          ),
          backgroundColor: Colors.redAccent,
          duration: const Duration(seconds: 4),
        ),
      );
      return;
    }

    final newTugas = {
      'title': _namaPekerjaanCtrl.text,
      'kategori': _selectedKategori ?? '',
      'time': _selectedTime?.format(context) ?? '-:--',
      'client': 'Pemberi Jasa',
      'price': 'Rp ${_upahCtrl.text}',
      'status': 'Menunggu pekerja',
      'isWaiting': true,
      'detail': _detailCtrl.text,
      'lokasiAwal': _lokasiAwalCtrl.text,
      'lokasiTujuan': butuhLokasiTujuan ? _lokasiTujuanCtrl.text : '',
      'tanggal': _selectedDate != null
          ? '${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}'
          : '-',
      'jam': _selectedTime?.format(context) ?? '-:--',
      'fotoPath': _pickedImagePath ?? '',
      'metodePembayaran': _selectedMetode,
      'kategoriPekerjaan': _kategoriPekerjaan,
      'tipeRekrutmen': _tipeRekrutmen,
      'kuotaPekerja': _kuotaPekerja,
      'acceptedWorkers': <dynamic>[],
      'applicants': <dynamic>[],
    };

    widget.onTaskAdded?.call(newTugas);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailPostingPage(
          kategori: _selectedKategori!,
          namaPekerjaan: _namaPekerjaanCtrl.text,
          detail: _detailCtrl.text,
          lokasiAwal: _lokasiAwalCtrl.text,
          lokasiTujuan: butuhLokasiTujuan ? _lokasiTujuanCtrl.text : '',
          tanggal: _selectedDate,
          jam: _selectedTime,
          upah: _upahCtrl.text,
          fotoPath: _pickedImagePath,
          metodePembayaran: _selectedMetode,
          kategoriPekerjaan: _kategoriPekerjaan,
          tipeRekrutmen: _tipeRekrutmen,
          kuotaPekerja: _kuotaPekerja,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _namaPekerjaanCtrl.dispose();
    _detailCtrl.dispose();
    _lokasiAwalCtrl.dispose();
    _lokasiTujuanCtrl.dispose();
    _upahCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Formulir JasaMu',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kategori
              _buildSectionLabel('Kategori'),
              const SizedBox(height: 8),
              _buildDropdown(),
              const SizedBox(height: 20),

              // Nama Pekerjaan
              _buildSectionLabel('Nama Pekerjaan'),
              const SizedBox(height: 8),
              _buildTextField(_namaPekerjaanCtrl, 'Tulis nama pekerjaannya'),
              const SizedBox(height: 20),

              // Detail Pekerjaan
              _buildSectionLabel('Detail Pekerjaan'),
              const SizedBox(height: 8),
              _buildTextField(
                _detailCtrl,
                'Jelaskan sedetail mungkin',
                maxLines: 4,
              ),
              const SizedBox(height: 20),

              // Lokasi Awal
              _buildSectionLabel('Lokasi Awal'),
              const SizedBox(height: 8),
              LocationAutocompleteField(
                controller: _lokasiAwalCtrl,
                hint: 'Cari kecamatan, kota, atau provinsi awal...',
                accentColor: _orange,
              ),
              const SizedBox(height: 20),

              // Lokasi Tujuan (Hanya muncul jika kategori Tenaga Angkut atau Kurir/Titip Beli/Antrean)
              if (_isLokasiTujuanRequired()) ...[
                _buildSectionLabel('Lokasi Tujuan'),
                const SizedBox(height: 8),
                LocationAutocompleteField(
                  controller: _lokasiTujuanCtrl,
                  hint: 'Cari kecamatan, kota, atau provinsi tujuan...',
                  accentColor: _orange,
                ),
                const SizedBox(height: 20),
              ],

              // Tanggal
              _buildSectionLabel('Tanggal'),
              const SizedBox(height: 8),
              _buildDateTimePicker(
                icon: Icons.calendar_today_outlined,
                hint: _selectedDate == null
                    ? '-- Pilih Tanggal --'
                    : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                onTap: _pickDate,
              ),
              const SizedBox(height: 20),

              // Jam
              _buildSectionLabel('Jam'),
              const SizedBox(height: 8),
              _buildDateTimePicker(
                icon: Icons.access_time_outlined,
                hint: _selectedTime == null
                    ? '-- Pilih Waktu --'
                    : _selectedTime!.format(context),
                onTap: _pickTime,
              ),
              const SizedBox(height: 20),

              // Foto Pekerjaan
              _buildSectionLabel('Foto Pekerjaan'),
              const SizedBox(height: 4),
              const Text(
                'Lampirkan foto agar pekerja lebih memahami tugas yang dibutuhkan',
                style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 10),
              _buildFotoField(),
              const SizedBox(height: 20),

              // Upah
              _buildSectionLabel('Upah yang ditawarkan'),
              const SizedBox(height: 8),
              _buildUpahField(),
              const SizedBox(height: 20),

              // Metode Pembayaran
              _buildSectionLabel('Metode Pembayaran'),
              const SizedBox(height: 8),
              _buildPaymentMethodPicker(),
              const SizedBox(height: 28),

              // ===== KATEGORI PEKERJAAN =====
              _buildSectionLabel('Kategori Pekerjaan'),
              const SizedBox(height: 4),
              const Text(
                'Tentukan siapa yang bisa melihat dan mengambil pekerjaan ini',
                style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 10),
              _buildKategoriPekerjaanPicker(),
              const SizedBox(height: 28),

              // ===== TIPE REKRUTMEN =====
              _buildSectionLabel('Tipe Rekrutmen Pekerja'),
              const SizedBox(height: 4),
              const Text(
                'Pilih cara pekerja bergabung ke pekerjaan Anda',
                style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 10),
              _buildTipeRekrutmenPicker(),
              const SizedBox(height: 28),

              // ===== JUMLAH ORANG YANG DIBUTUHKAN =====
              _buildSectionLabel('Jumlah Orang yang Dibutuhkan'),
              const SizedBox(height: 4),
              const Text(
                'Loker tetap muncul di aplikasi sampai seluruh kuota pekerja terpenuhi',
                style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 10),
              _buildKuotaPekerjaPicker(),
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Kembali',
                        style: TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _onSelanjutnya,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _orange,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Selanjutnya',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: _orange,
        fontWeight: FontWeight.bold,
        fontSize: 14,
      ),
    );
  }

  Widget _buildDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedKategori,
          isExpanded: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          hint: const Text(
            '-- Pilih Kategori Pekerjaan --',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          items: _kategoris
              .map(
                (k) => DropdownMenuItem(
                  value: k,
                  child: Text(k, style: const TextStyle(fontSize: 13)),
                ),
              )
              .toList(),
          onChanged: (val) {
            setState(() {
              _selectedKategori = val;
              if (!_isLokasiTujuanRequired()) {
                _lokasiTujuanCtrl.clear();
              }
            });
          },
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController ctrl,
    String hint, {
    int maxLines = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: ctrl,
        maxLines: maxLines,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  // _buildLocationField dihapus — digantikan oleh LocationAutocompleteField widget

  Widget _buildDateTimePicker({
    required IconData icon,
    required String hint,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                hint,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ),
            Icon(icon, color: _orange.withValues(alpha: 0.7), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFotoField() {
    if (_pickedImagePath != null && _pickedImagePath!.isNotEmpty) {
      // Foto sudah dipilih — tampilkan preview
      return Stack(
        children: [
          Container(
            height: 180,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _orange.withValues(alpha: 0.4),
                width: 2,
              ),
            ),
            child: AppImage(
              path: _pickedImagePath!,
              fit: BoxFit.cover,
              borderRadius: BorderRadius.circular(13),
            ),
          ),
          // Tombol ubah/hapus
          Positioned(
            top: 8,
            right: 8,
            child: Row(
              children: [
                GestureDetector(
                  onTap: _showImageSourceSheet,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Color(0xFF2563EB),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => setState(() => _pickedImagePath = null),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Label
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(13),
                  bottomRight: Radius.circular(13),
                ),
              ),
              child: const Text(
                '✓  Foto berhasil dilampirkan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Belum ada foto — tampilkan picker area
    return GestureDetector(
      onTap: _showImageSourceSheet,
      child: Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.grey.shade300,
            style: BorderStyle.solid,
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _orange.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_photo_alternate_rounded,
                color: _orange,
                size: 32,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Tambah Foto Pekerjaan',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(
                  Icons.camera_alt_rounded,
                  size: 13,
                  color: Color(0xFF64748B),
                ),
                SizedBox(width: 4),
                Text(
                  'Kamera',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                SizedBox(width: 16),
                Icon(
                  Icons.photo_library_rounded,
                  size: 13,
                  color: Color(0xFF64748B),
                ),
                SizedBox(width: 4),
                Text(
                  'Galeri',
                  style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpahField() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 16),
            child: Text(
              'Rp',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: _upahCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: '___________',
                hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodPicker() {
    final bool isSaldoSelected = _selectedMetode == 'Saldo JasaMu';

    return Row(
      children: [
        // Opsi Tunai (Cash)
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedMetode = 'Tunai'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: BoxDecoration(
                color: !isSaldoSelected
                    ? const Color(0xFFF0FDF4)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: !isSaldoSelected
                      ? const Color(0xFF16A34A)
                      : Colors.transparent,
                  width: 1.8,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.payments_rounded,
                        color: !isSaldoSelected
                            ? const Color(0xFF16A34A)
                            : Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Tunai (Cash)',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: !isSaldoSelected
                              ? const Color(0xFF16A34A)
                              : const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Bayar langsung saat selesai',
                    style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Opsi Saldo JasaMu
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedMetode = 'Saldo JasaMu'),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: BoxDecoration(
                color: isSaldoSelected
                    ? const Color(0xFFFFF7ED)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSaldoSelected ? _orange : Colors.transparent,
                  width: 1.8,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_rounded,
                        color: isSaldoSelected ? _orange : Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Saldo JasaMu',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isSaldoSelected
                              ? _orange
                              : const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tersedia: ${formatRupiah(widget.saldo)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ===== Widget Pemilih Kategori Pekerjaan =====
  Widget _buildKategoriPekerjaanPicker() {
    return Row(
      children: [
        // Umum
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _kategoriPekerjaan = 'Umum'),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: BoxDecoration(
                color: _kategoriPekerjaan == 'Umum'
                    ? const Color(0xFFEFF6FF)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _kategoriPekerjaan == 'Umum'
                      ? const Color(0xFF2563EB)
                      : Colors.grey.shade200,
                  width: 1.8,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: _kategoriPekerjaan == 'Umum'
                              ? const Color(0xFF2563EB).withValues(alpha: 0.1)
                              : Colors.grey.shade200,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.public_rounded,
                          size: 16,
                          color: _kategoriPekerjaan == 'Umum'
                              ? const Color(0xFF2563EB)
                              : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Umum',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: _kategoriPekerjaan == 'Umum'
                              ? const Color(0xFF1D4ED8)
                              : const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Semua mitra bisa melihat & mengambil',
                    style: TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Persyarikatan
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _kategoriPekerjaan = 'Persyarikatan'),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              decoration: BoxDecoration(
                color: _kategoriPekerjaan == 'Persyarikatan'
                    ? const Color(0xFFECFDF5)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _kategoriPekerjaan == 'Persyarikatan'
                      ? const Color(0xFF047857)
                      : Colors.grey.shade200,
                  width: 1.8,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: _kategoriPekerjaan == 'Persyarikatan'
                              ? const Color(0xFF047857).withValues(alpha: 0.1)
                              : Colors.grey.shade200,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.wb_sunny_rounded,
                          size: 16,
                          color: _kategoriPekerjaan == 'Persyarikatan'
                              ? const Color(0xFF047857)
                              : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Persyarikatan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: _kategoriPekerjaan == 'Persyarikatan'
                              ? const Color(0xFF047857)
                              : const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Instansi Muhammadiyah (Prioritas di posisi teratas)',
                    style: TextStyle(fontSize: 10, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ===== Widget Pemilih Tipe Rekrutmen =====
  Widget _buildTipeRekrutmenPicker() {
    return Column(
      children: [
        // Bebas
        GestureDetector(
          onTap: () => setState(() => _tipeRekrutmen = 'Bebas'),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _tipeRekrutmen == 'Bebas'
                  ? const Color(0xFFEFF6FF)
                  : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _tipeRekrutmen == 'Bebas'
                    ? const Color(0xFF2563EB)
                    : Colors.grey.shade200,
                width: 1.8,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _tipeRekrutmen == 'Bebas'
                        ? const Color(0xFF2563EB).withValues(alpha: 0.12)
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.flash_on_rounded,
                    color: _tipeRekrutmen == 'Bebas'
                        ? const Color(0xFF2563EB)
                        : Colors.grey,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bebas',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: _tipeRekrutmen == 'Bebas'
                              ? const Color(0xFF1D4ED8)
                              : const Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Semua mitra bisa langsung ambil & mulai pekerjaan',
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _tipeRekrutmen == 'Bebas'
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: _tipeRekrutmen == 'Bebas'
                      ? const Color(0xFF2563EB)
                      : Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Verifikasi
        GestureDetector(
          onTap: () => setState(() => _tipeRekrutmen = 'Verifikasi'),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _tipeRekrutmen == 'Verifikasi'
                  ? const Color(0xFFFFF7ED)
                  : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _tipeRekrutmen == 'Verifikasi'
                    ? _orange
                    : Colors.grey.shade200,
                width: 1.8,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _tipeRekrutmen == 'Verifikasi'
                        ? _orange.withValues(alpha: 0.12)
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.how_to_reg_rounded,
                    color: _tipeRekrutmen == 'Verifikasi' ? _orange : Colors.grey,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verifikasi',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: _tipeRekrutmen == 'Verifikasi'
                              ? _orange
                              : const Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Mitra ajukan diri, Anda pilih berdasarkan rating & pengalaman',
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _tipeRekrutmen == 'Verifikasi'
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: _tipeRekrutmen == 'Verifikasi'
                      ? _orange
                      : Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===== Widget Pemilih Kuota Pekerja (Jumlah Orang yang Dibutuhkan) =====
  Widget _buildKuotaPekerjaPicker() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.group_rounded,
              color: Color(0xFF2563EB),
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kuota Pekerja',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$_kuotaPekerja orang dibutuhkan',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Stepper Button [-] count [+]
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                // Tombol Kurang
                InkWell(
                  onTap: _kuotaPekerja > 1
                      ? () => setState(() => _kuotaPekerja--)
                      : null,
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(11)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Icon(
                      Icons.remove_rounded,
                      size: 18,
                      color: _kuotaPekerja > 1 ? const Color(0xFF1E293B) : Colors.grey.shade300,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  color: const Color(0xFFF8FAFC),
                  child: Text(
                    '$_kuotaPekerja',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                // Tombol Tambah
                InkWell(
                  onTap: () => setState(() => _kuotaPekerja++),
                  borderRadius: const BorderRadius.horizontal(right: Radius.circular(11)),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Icon(
                      Icons.add_rounded,
                      size: 18,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
