import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/main.dart';

void main() {
  testWidgets('HomeScreen tampil dan navigasi ke DetailScreen berhasil',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Verifikasi elemen utama di HomeScreen
    expect(find.text('Tugas Pertemuan 5'), findsOneWidget);
    expect(find.text('Lihat Detail Profil'), findsOneWidget);

    // Tap tombol navigasi ke DetailScreen
    await tester.tap(find.text('Lihat Detail Profil'));
    await tester.pumpAndSettle();

    // Verifikasi perpindahan ke DetailScreen
    expect(find.text('Detail Profil'), findsOneWidget);
    expect(find.text('Tentang Saya'), findsOneWidget);
    expect(find.text('Gallery Aktivitas'), findsOneWidget);

    // Tap tombol Kembali untuk kembali ke HomeScreen
    await tester.tap(find.text('Kembali'));
    await tester.pumpAndSettle();

    expect(find.text('Lihat Detail Profil'), findsOneWidget);
  });
}