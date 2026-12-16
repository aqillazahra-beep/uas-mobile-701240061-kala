import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/kegiatan_provider.dart';
import '../widgets/kegiatan_card.dart';
import 'detail_kegiatan_screen.dart';
import 'form_kegiatan_screen.dart';
import 'riwayat_screen.dart';
import 'template_screen.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<KegiatanProvider>();
    final hariIni = DateTime.now();
    final jadwal = p.kegiatanPadaTanggal(hariIni);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kala'),
        actions: [
          IconButton(
            icon: const Icon(Icons.playlist_add),
            tooltip: 'Template',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TemplateScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            tooltip: 'Riwayat',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RiwayatScreen()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FormKegiatanScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/bg_beranda.png', fit: BoxFit.cover),
          // lapisan putih transparan supaya teks tetap terbaca
          Container(color: Colors.white.withValues(alpha: 0.55)),
          _isi(context, p, hariIni, jadwal),
        ],
      ),
    );
  }

  Widget _isi(
    BuildContext context,
    KegiatanProvider p,
    DateTime hariIni,
    List jadwal,
  ) {
    // 1. Loading
    if (p.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    // 2. Error
    if (p.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48),
              const SizedBox(height: 12),
              Text(p.error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(onPressed: p.muat, child: const Text('Coba lagi')),
            ],
          ),
        ),
      );
    }

    final progres = p.progres(hariIni);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEEE, d MMMM y', 'id_ID').format(hariIni),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: progres),
              const SizedBox(height: 4),
              Text('${(progres * 100).round()}% selesai hari ini'),
            ],
          ),
        ),
        // 3. Kosong
        if (jadwal.isEmpty)
          const Expanded(
            child: Center(
              child: Text(
                'Belum ada jadwal hari ini.\nTekan Tambah untuk membuat.',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: jadwal.length,
              itemBuilder: (context, i) {
                final k = jadwal[i];
                return KegiatanCard(
                  kegiatan: k,
                  selesai: p.isSelesai(k.id!, hariIni),
                  onToggle: () => p.toggleSelesai(k.id!, hariIni),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailKegiatanScreen(kegiatan: k),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
