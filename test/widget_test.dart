import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sehat_rasa_diet/main.dart';
import 'package:sehat_rasa_diet/views/settings/settings_screen.dart';

void main() {
  testWidgets('Alur onboarding 4 langkah menuju Home berjalan lancar',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const DietApp());
    await tester.pumpAndSettle();

    expect(find.text('SehatRasa'), findsOneWidget);
    expect(find.text('Langkah 1 dari 4'), findsOneWidget);

    // Pilih Gender -> Lanjut ke Berat -> Tinggi -> Usia -> Masuk Home
    await tester.tap(find.text('Laki-laki'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Langkah 2 dari 4'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Langkah 3 dari 4'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Langkah 4 dari 4'), findsOneWidget);

    await tester.tap(find.text('Mulai Diet Sehat'));
    await tester.pumpAndSettle();

    // Sudah masuk ke Home dengan Bottom Navigation lengkap
    expect(find.text('Air Minum: 0 / 8 gelas'), findsOneWidget);
    expect(find.text('Olahraga'), findsOneWidget);
    expect(find.text('Riwayat'), findsOneWidget);
    expect(find.text('Favorit'), findsOneWidget);
    expect(find.text('Setting'), findsOneWidget);
  });

  testWidgets('Tracker air minum, navigasi 5 tab, dan halaman setting bekerja',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      'user_profile_v1': jsonEncode({
        'gender': 'female',
        'weightKg': 75.0,
        'heightCm': 160.0,
        'ageYears': 28,
      }),
    });

    await tester.pumpWidget(const DietApp());
    await tester.pumpAndSettle();

    // Tambah air minum 1 gelas
    await tester.tap(find.byTooltip('Tambah air'));
    await tester.pumpAndSettle();
    expect(find.text('Air Minum: 1 / 8 gelas'), findsOneWidget);

    // Pindah ke tab Olahraga
    await tester.tap(find.text('Olahraga'));
    await tester.pumpAndSettle();
    expect(find.text('Olahraga Disarankan'), findsOneWidget);

    // Pindah ke tab Riwayat
    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Makanan'), findsOneWidget);

    // Pindah ke tab Favorit
    await tester.tap(find.text('Favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Makanan Favorit'), findsOneWidget);

    // Pindah ke tab Setting
    await tester.tap(find.text('Setting'));
    await tester.pumpAndSettle();
    expect(find.text('PROGRES BERAT BADAN'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('PENGINGAT DIET HARIAN'),
      200,
      scrollable: find.descendant(
        of: find.byType(SettingsScreen),
        matching: find.byType(Scrollable),
      ).first,
    );
    expect(find.text('PENGINGAT DIET HARIAN'), findsOneWidget);
  });
}
