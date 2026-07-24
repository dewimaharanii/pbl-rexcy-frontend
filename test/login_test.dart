import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rempang_eco_city/screens/login.dart';

void main() {
  testWidgets('Menampilkan halaman login',
      (WidgetTester tester) async {

    await tester.pumpWidget(
      const MaterialApp(
        home: LoginScreen(),
      ),
    );

    // Sesuaikan dengan tulisan yang benar di LoginScreen
    expect(find.text('Selamat Datang'), findsOneWidget);
  });
}