import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retrograde_cosmic/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the title is displayed
    expect(find.text('Gestor de Cheques'), findsOneWidget);
    
    // Verify dashboard cards exist (by title substring or just one)
    expect(find.text('Vencen Hoy'), findsOneWidget);
  });
}
