import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:retrograde_cosmic/providers.dart';
import 'package:retrograde_cosmic/screens/home_screen.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (Platform.isWindows || Platform.isLinux) {
    // Initialize FFI
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Initialize locale data for dates if needed, usually nice for date formatting
  // await initializeDateFormatting('es'); // Requires intl dependency setup properly
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider()),
      ],
      child: MaterialApp(
        title: 'Gestor de Cheques',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
          // Customizing input decoration theme for consistency
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
            filled: true,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
