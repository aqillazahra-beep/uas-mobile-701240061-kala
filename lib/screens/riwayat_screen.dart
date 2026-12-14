import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/kegiatan_provider.dart';

class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<KegiatanProvider>();
    final sekarang = DateTime.now();
    final tujuhHari = List.generate(
      7,
      (i) => sekarang.subtract(Duration(days: i)),
    );

    // rata-rata hanya dari hari yang punya jadwal
    final adaJadwal = tujuhHari
        .where((t) => p.kegiatanPadaTanggal(t).isNotEmpty)
        .toList();
    final rata = adaJadwal.isEmpty
        ? 0.0
        : adaJadwal.map(p.progres).reduce((a, b) => a + b) / adaJadwal.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat 7 Hari')),
      body: p.semuaKegiatan.isEmpty
          ? const Center(
              child: Text(
                'Belum ada data.\nTambah kegiatan dulu.',
                textAlign: TextAlign.center,
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          '${(rata * 100).round()}%',
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const Text('rata-rata selesai (7 hari terakhir)'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ...tujuhHari.map((t) {
                  final jadwal = p.kegiatanPadaTanggal(t);
                  final selesai = jadwal
                      .where((k) => p.isSelesai(k.id!, t))
                      .length;
                  return ListTile(
                    title: Text(DateFormat('EEEE, d MMM', 'id_ID').format(t)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: LinearProgressIndicator(value: p.progres(t)),
                    ),
                    trailing: Text(
                      jadwal.isEmpty ? '-' : '$selesai/${jadwal.length}',
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
