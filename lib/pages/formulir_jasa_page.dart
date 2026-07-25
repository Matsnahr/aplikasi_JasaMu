import 'package:flutter/material.dart';
import 'detail_posting_page.dart';

class FormulirJasaPage extends StatefulWidget {
  final void Function(Map<String, dynamic>)? onTaskAdded;

  const FormulirJasaPage({super.key, this.onTaskAdded});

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

  final List<String> _kategoris = [
    'Antar Barang',
    'Bersih-Bersih Rumah',
    'Bantu Pindahan',
    'Jaga Stand / Bazaar',
    'Promosi Produk',
    'Administrasi',
    'Lainnya',
  ];

  static const Color _orange = Color(0xFFEA580C);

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

  void _onSelanjutnya() {
    if (_selectedKategori == null ||
        _namaPekerjaanCtrl.text.isEmpty ||
        _lokasiAwalCtrl.text.isEmpty ||
        _lokasiTujuanCtrl.text.isEmpty ||
        _upahCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Harap lengkapi semua field yang diperlukan')),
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
      'lokasiTujuan': _lokasiTujuanCtrl.text,
      'tanggal': _selectedDate != null
          ? '${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}'
          : '-',
      'jam': _selectedTime?.format(context) ?? '-:--',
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
          lokasiTujuan: _lokasiTujuanCtrl.text,
          tanggal: _selectedDate,
          jam: _selectedTime,
          upah: _upahCtrl.text,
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
              _buildTextField(_detailCtrl, 'Jelaskan sedetail mungkin', maxLines: 4),
              const SizedBox(height: 20),

              // Lokasi Awal
              _buildSectionLabel('Lokasi Awal'),
              const SizedBox(height: 8),
              _buildLocationField(_lokasiAwalCtrl, 'Masukkan alamat / pilih di peta'),
              const SizedBox(height: 20),

              // Lokasi Tujuan
              _buildSectionLabel('Lokasi Tujuan'),
              const SizedBox(height: 8),
              _buildLocationField(_lokasiTujuanCtrl, 'Masukkan alamat / pilih di peta'),
              const SizedBox(height: 20),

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
              const SizedBox(height: 8),
              _buildFotoField(),
              const SizedBox(height: 20),

              // Upah
              _buildSectionLabel('Upah yang ditawarkan'),
              const SizedBox(height: 8),
              _buildUpahField(),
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
                      child: const Text('Kembali', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _onSelanjutnya,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _orange,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Selanjutnya', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
      style: const TextStyle(color: _orange, fontWeight: FontWeight.bold, fontSize: 14),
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
          hint: const Text('-- Pilih Kategori Pekerjaan --', style: TextStyle(color: Colors.grey, fontSize: 13)),
          items: _kategoris.map((k) => DropdownMenuItem(value: k, child: Text(k))).toList(),
          onChanged: (val) => setState(() => _selectedKategori = val),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, {int maxLines = 1}) {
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
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildLocationField(TextEditingController ctrl, String hint) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: ctrl,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Icon(Icons.location_on_outlined, color: _orange.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimePicker({required IconData icon, required String hint, required VoidCallback onTap}) {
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
              child: Text(hint, style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ),
            Icon(icon, color: _orange.withValues(alpha: 0.7), size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildFotoField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text('Tempel foto / buka kamera', style: TextStyle(color: Colors.grey, fontSize: 13)),
          ),
          Icon(Icons.camera_alt_outlined, color: _orange.withValues(alpha: 0.7), size: 20),
        ],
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
            child: Text('Rp', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF1E293B))),
          ),
          Expanded(
            child: TextField(
              controller: _upahCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: '___________',
                hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
