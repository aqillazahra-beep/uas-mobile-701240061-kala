import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'providers/kegiatan_provider.dart';
import 'screens/beranda_screen.dart';
import 'services/notifikasi_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await NotifikasiService.instance.init();
  runApp(const KalaApp());
}

class KalaApp extends StatelessWidget {
  const KalaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => KegiatanProvider()..muat(),
      child: MaterialApp(
        title: 'Kala',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D6B)),
        ),
        home: const BerandaScreen(),
      ),
    );
  }
}
