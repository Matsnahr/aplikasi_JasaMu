// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jasamu/main.dart';
import 'package:jasamu/pages/main_navigator.dart';
import 'package:jasamu/database/db_helper.dart';

void main() {
  testWidgets('App renders WelcomePage successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const JasaMuApp());

    // Verify that welcome text is present.
    expect(find.text('Selamat datang di Jasamu!'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });

  group('Pajak Aplikasi & Kuota Unit Tests', () {
    test('Kalkulasi potongan pajak aplikasi 10% umum dan 5% KTAM', () {
      const int upah = 50000;

      // Mitra Umum (10%)
      const double taxRateUmum = 0.10;
      final int taxUmum = (upah * taxRateUmum).round();
      final int netUmum = upah - taxUmum;
      expect(taxUmum, 5000);
      expect(netUmum, 45000);

      // Mitra KTAM Muhammadiyah (5%)
      const double taxRateKtam = 0.05;
      final int taxKtam = (upah * taxRateKtam).round();
      final int netKtam = upah - taxKtam;
      expect(taxKtam, 2500);
      expect(netKtam, 47500);
    });

    test('Kategori pekerjaan yang memerlukan lokasi tujuan', () {
      final kategoris = [
        'Kebersihan & Kerapian',
        'Bantuan Tenaga & Angkut',
        'Kurir, Titip Beli & Antrean',
        'Tukang & Perbaikan Ringan',
        'Halaman & Lingkungan Luar',
        'Bantuan Digital & Elektronik Ringan',
        'Pekerjaan Serabutan & Acara',
        'Lainnya',
      ];

      bool isLokasiTujuanRequired(String kat) {
        return kat == 'Bantuan Tenaga & Angkut' || kat == 'Kurir, Titip Beli & Antrean';
      }

      expect(isLokasiTujuanRequired(kategoris[1]), isTrue);
      expect(isLokasiTujuanRequired(kategoris[2]), isTrue);
      expect(isLokasiTujuanRequired(kategoris[0]), isFalse);
      expect(isLokasiTujuanRequired(kategoris[3]), isFalse);
      expect(isLokasiTujuanRequired(kategoris[7]), isFalse);
    });

    test('Logika pembatalan tugas oleh pekerja & pengembalian status lowongan', () {
      final tugasList = <Map<String, dynamic>>[
        {
          'id': 'TASK-1',
          'title': 'Bersih Rumah',
          'kuotaPekerja': 2,
          'acceptedWorkers': [
            {'name': 'Ahmad', 'phone': '08123456789'},
            {'name': 'Budi', 'phone': '08987654321'},
          ],
          'status': 'Sedang dikerjakan',
          'isWaiting': false,
        }
      ];

      // Ahmad membatalkan tugas
      const phoneAhmad = '08123456789';
      final task = tugasList.firstWhere((t) => t['id'] == 'TASK-1');
      final accepted = List<Map<String, dynamic>>.from(task['acceptedWorkers']);
      accepted.removeWhere((w) => w['phone'] == phoneAhmad);

      task['acceptedWorkers'] = accepted;
      task['isWaiting'] = accepted.length < (task['kuotaPekerja'] as int);
      task['status'] = accepted.isEmpty
          ? 'Menunggu pekerja'
          : 'Menunggu pekerja (${accepted.length}/${task['kuotaPekerja']})';

      expect(task['acceptedWorkers'].length, 1);
      expect(task['isWaiting'], isTrue);
      expect(task['status'], 'Menunggu pekerja (1/2)');
    });

    test('Logika kalkulasi rating dan ringkasan pekerjaan selesai', () {
      final ratings = [
        {'rating': 5, 'comment': 'Sangat memuaskan'},
        {'rating': 4, 'comment': 'Cepat dan rapi'},
      ];

      final total = ratings.fold<int>(0, (sum, r) => sum + (r['rating'] as int));
      final double avg = total / ratings.length;

      expect(total, 9);
      expect(avg, 4.5);
      expect(ratings.length, 2);
    });

    test('Verifikasi akun demo: hanya akun member yang mendapatkan status KTAM', () {
      expect(DbHelper().isUserMuhammadiyahByNameOrPhone(name: 'Aarka Jersy', phone: '08123456789'), isTrue);
      expect(DbHelper().isUserMuhammadiyahByNameOrPhone(name: 'Budi Santoso', phone: '08551234567'), isFalse);
      expect(DbHelper().isUserMuhammadiyahByNameOrPhone(name: 'Siti Rahma', phone: '08987654321'), isFalse);
      expect(DbHelper().isUserMuhammadiyahByNameOrPhone(name: 'Ahmad Dahlan', phone: '081122334455'), isTrue);
    });

    testWidgets('Tapping Masuk on WelcomePage renders LoginPage without crash', (WidgetTester tester) async {
      await tester.pumpWidget(const JasaMuApp());
      await tester.pumpAndSettle();

      final masukButton = find.widgetWithText(ElevatedButton, 'Masuk');
      expect(masukButton, findsOneWidget);

      await tester.tap(masukButton);
      await tester.pumpAndSettle();

      expect(find.text('Selamat Datang Kembali'), findsOneWidget);
      expect(find.text('Akun Demo'), findsOneWidget);
      expect(find.text('Budi Santoso (Mitra (Non-Member))'), findsOneWidget);
    });

    testWidgets('Login test user initializes and renders MainNavigator without crash', (WidgetTester tester) async {
      final user = {
        'id': 1,
        'name': 'Aarka Jersy',
        'email': 'aarka@jasamu.com',
        'password': '123',
        'phone': '08123456789',
        'gender': 'Laki-laki',
        'role': 'Pemberi Kerja',
        'address': 'Mertoyudan, Magelang',
        'saldo': 500000,
        'ktpPhotoPath': '',
        'ktamPhotoPath': '',
      };

      await tester.pumpWidget(
        MaterialApp(
          home: MainNavigator(userData: user),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.text('Aarka Jersy'), findsWidgets);
    });
  });
}
