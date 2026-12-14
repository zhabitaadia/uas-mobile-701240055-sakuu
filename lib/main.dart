import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'providers/transaksi_provider.dart';
import 'screens/beranda_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const SakuuApp());
}

class SakuuApp extends StatelessWidget {
  const SakuuApp({super.key});

  @override
  Widget build(BuildContext context) {
    const hijau = Color(0xFF1F6B3A);
    final skema = ColorScheme.fromSeed(
      seedColor: hijau,
      brightness: Brightness.light,
    );

    return ChangeNotifierProvider(
      create: (_) => TransaksiProvider(),
      child: MaterialApp(
        title: 'Sakuu',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: skema,
          scaffoldBackgroundColor: const Color(0xFFF5F1E8),
          appBarTheme: const AppBarTheme(
            backgroundColor: hijau,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: hijau,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        home: const BerandaScreen(),
      ),
    );
  }
}