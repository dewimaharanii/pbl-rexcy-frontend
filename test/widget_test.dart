import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rempang_eco_city/main.dart';

void main() {
  testWidgets('Aplikasi Rexcy berhasil dijalankan',
      (WidgetTester tester) async {

    await tester.pumpWidget(const ExcyApp());

    // Jalankan timer splash
    await tester.pump(const Duration(seconds: 3));

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}