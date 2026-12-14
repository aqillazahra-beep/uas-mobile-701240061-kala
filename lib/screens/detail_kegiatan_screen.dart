import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kegiatan.dart';
import '../providers/kegiatan_provider.dart';
import 'form_kegiatan_screen.dart';

class DetailKegiatanScreen extends StatelessWidget {
  static const _namaHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];
  final Kegiatan kegiatan;
  const DetailKegiatanScreen({super.key, required this.kegiatan});

  Future<void> _konfirmasiHapus(BuildContext context, Kegiatan k) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus kegiatan?'),
        content: Text('"${k.judul}" akan dihapus beserta riwayatnya.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya == true && context.mounted) {
      await context.read<KegiatanProvider>().hapus(k.id!);
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<KegiatanProvider>();
    // ambil data terbaru (kalau habis diubah), cadangan: data kiriman
    final k =
        p.semuaKegiatan.where((e) => e.id == kegiatan.id).firstOrNull ??
        kegiatan;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Kegiatan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FormKegiatanScreen(kegiatan: k),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => _konfirmasiHapus(context, k),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(k.judul, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.category),
            title: Text(k.kategori == 'ibadah' ? 'Ibadah' : 'Harian'),
          ),
          ListTile(leading: const Icon(Icons.access_time), title: Text(k.jam)),
          ListTile(
            leading: const Icon(Icons.repeat),
            title: Text(k.hari.map((h) => _namaHari[h - 1]).join(', ')),
          ),
          ListTile(
            leading: const Icon(Icons.notes),
            title: Text(k.catatan.isEmpty ? 'Tidak ada catatan' : k.catatan),
          ),
        ],
      ),
    );
  }
}
