import 'package:flutter/material.dart';
import 'filter_page.dart';
import '../widgets/job_card.dart';

class TemukanPekerjaanPage extends StatelessWidget {
  final List<Map<String, dynamic>> tugasList;
  final Function(Map<String, dynamic>) onAmbilPekerjaan;
  final Map<String, dynamic>? currentUserData;

  const TemukanPekerjaanPage({
    super.key,
    required this.tugasList,
    required this.onAmbilPekerjaan,
    this.currentUserData,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context), // Tombol kembali
        ),
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFF0F0F0),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const TextField(
            decoration: InputDecoration(
              hintText: 'Antar',
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              _buildDropdown('Location'),
              const SizedBox(width: 8),
              _buildDropdown('Pendapatan'),
              const SizedBox(width: 8),
              _buildDropdown('Gender'),
              const Spacer(),
              // Navigasi ke Halaman Filter
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const FilterPage()),
                  );
                },
                child: const Text(
                  'Filter',
                  style: TextStyle(
                    color: Color(0xFF2563EB),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Builder(builder: (context) {
            final availableTasks = tugasList.where((t) => t['isWaiting'] == true).toList();
            // Prioritas: Pekerjaan Persyarikatan (Instansi Muhammadiyah) selalu di paling atas
            availableTasks.sort((a, b) {
              final aIsPersyarikatan = (a['kategoriPekerjaan'] ?? '') == 'Persyarikatan';
              final bIsPersyarikatan = (b['kategoriPekerjaan'] ?? '') == 'Persyarikatan';
              if (aIsPersyarikatan && !bIsPersyarikatan) return -1;
              if (!aIsPersyarikatan && bIsPersyarikatan) return 1;
              return 0;
            });

            if (availableTasks.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Text('Belum ada pekerjaan tersedia', style: TextStyle(color: Colors.grey)),
                ),
              );
            }

            return Column(
              children: availableTasks.map((tugas) {
                return buildJobCard(
                  context,
                  tugas,
                  () => onAmbilPekerjaan(tugas),
                  currentUserData: currentUserData,
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDropdown(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Text(
            text,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
          const Icon(Icons.arrow_drop_down, size: 16),
        ],
      ),
    );
  }
}
