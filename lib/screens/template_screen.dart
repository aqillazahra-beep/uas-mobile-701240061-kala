import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/template_kegiatan.dart';
import '../models/kegiatan.dart';
import '../providers/kegiatan_provider.dart';

class TemplateScreen extends StatefulWidget {
  const TemplateScreen({super.key});

  @override
  State<TemplateScreen> createState() => _TemplateScreenState();
}

class _TemplateScreenState extends State<TemplateScreen> {
  static const _namaHari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  final Set<TemplateKegiatan> _dipilih = {};

  bool _sudahAda(List<Kegiatan> ada, TemplateKegiatan t) =>
      ada.any((k) => k.judul == t.judul && k.jam == t.jam);

  String _teksHari(List<int> hari) => hari.length == 7
      ? 'Setiap hari'
      : hari.map((h) => _namaHari[h - 1]).join(', ');

  Future<void> _tambah() async {
    final provider = context.read<KegiatanProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final daftar = _dipilih
        .map(
          (t) => Kegiatan(
            judul: t.judul,
            kategori: t.kategori,
            jam: t.jam,
            hari: t.hari,
          ),
        )
        .toList();
    final jumlah = await provider.tambahBanyak(daftar);
    messenger.showSnackBar(
      SnackBar(content: Text('$jumlah kegiatan ditambahkan')),
    );
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final ada = context.watch<KegiatanProvider>().semuaKegiatan;

    return Scaffold(
      appBar: AppBar(title: const Text('Template Kegiatan')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _dipilih.isEmpty ? null : _tambah,
            child: Text('Tambah (${_dipilih.length})'),
          ),
        ),
      ),
      body: ListView(
        children: [
          for (final bagian in daftarTemplate.entries) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(
                bagian.key,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final t in bagian.value)
              CheckboxListTile(
                value: _sudahAda(ada, t) || _dipilih.contains(t),
                onChanged: _sudahAda(ada, t)
                    ? null
                    : (v) => setState(() {
                        v == true ? _dipilih.add(t) : _dipilih.remove(t);
                      }),
                title: Text(t.judul),
                subtitle: Text(
                  '${t.jam} • ${_teksHari(t.hari)}'
                  '${_sudahAda(ada, t) ? ' • sudah ada' : ''}',
                ),
              ),
          ],
        ],
      ),
    );
  }
}
