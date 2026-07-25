import 'package:flutter/material.dart';
import '../pages/detail_tugas_page.dart';

// Widget Card Pekerjaan (Digunakan di Beranda & Pencarian)
Widget buildJobCard(
  BuildContext context,
  Map<String, dynamic> tugas,
  VoidCallback onAmbil,
) {
  final title = tugas['title'] ?? '';
  final subtitle1 = tugas['kategori'] ?? '';
  final subtitle2 = '${tugas['lokasiAwal'] ?? ''} - ${tugas['lokasiTujuan'] ?? ''}';
  final price = tugas['price'] ?? '';

  return InkWell(
    onTap: () {
      // Navigasi ke Detail saat kartu dipencet
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DetailTugasPage(
            tugas: tugas,
            onAmbil: onAmbil,
          ),
        ),
      );
    },
    borderRadius: BorderRadius.circular(12),
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.work_outline,
                    color: Colors.grey,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle1,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        subtitle2,
                        style: const TextStyle(
                          color: Color(0xFF2563EB),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Text(
            price,
            style: const TextStyle(
              color: Color(0xFF2563EB),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    ),
  );
}
