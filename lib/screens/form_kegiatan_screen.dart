import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/kegiatan.dart';
import '../providers/kegiatan_provider.dart';

class FormKegiatanScreen extends StatefulWidget {
  final Kegiatan? kegiatan; // null = tambah, ada isi = ubah
  const FormKegiatanScreen({super.key, this.kegiatan});

  @override
  State<FormKegiatanScreen> createState() => _FormKegiatanScreenState();
}

class _FormKegiatanScreenState extends State<FormKegiatanScreen> {
  static const _namaHari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judul;
  late final TextEditingController _catatan;
  String _kategori = 'ibadah';
  TimeOfDay? _jam;
  final Set<int> _hari = {};
  bool _jamError = false;
  bool _hariError = false;

  bool get _modeUbah => widget.kegiatan != null;

  @override
  void initState() {
    super.initState();
    final k = widget.kegiatan;
    _judul = TextEditingController(text: k?.judul ?? '');
    _catatan = TextEditingController(text: k?.catatan ?? '');
    if (k != null) {
      _kategori = k.kategori;
      _hari.addAll(k.hari);
      final bagian = k.jam.split(':');
      _jam = TimeOfDay(
        hour: int.parse(bagian[0]),
        minute: int.parse(bagian[1]),
      );
    }
  }

  @override
  void dispose() {
    _judul.dispose();
    _catatan.dispose();
    super.dispose();
  }

  String _formatJam(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pilihJam() async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: _jam ?? TimeOfDay.now(),
    );
    if (hasil != null) {
      setState(() {
        _jam = hasil;
        _jamError = false;
      });
    }
  }

  Future<void> _simpan() async {
    final valid = _formKey.currentState!.validate();
    setState(() {
      _jamError = _jam == null;
      _hariError = _hari.isEmpty;
    });
    if (!valid || _jam == null || _hari.isEmpty) return;

    final provider = context.read<KegiatanProvider>();

    // cegah kegiatan ganda (nama dan jam sama)
    final judulBaru = _judul.text.trim().toLowerCase();
    final jamBaru = _formatJam(_jam!);
    final duplikat = provider.semuaKegiatan.any(
      (k) =>
          k.id != widget.kegiatan?.id &&
          k.judul.toLowerCase() == judulBaru &&
          k.jam == jamBaru,
    );
    if (duplikat) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kegiatan dengan nama dan jam yang sama sudah ada'),
        ),
      );
      return;
    }

    final data = Kegiatan(
      id: widget.kegiatan?.id,
      judul: _judul.text.trim(),
      kategori: _kategori,
      jam: jamBaru,
      hari: (_hari.toList()..sort()),
      catatan: _catatan.text.trim(),
      aktif: widget.kegiatan?.aktif ?? true,
    );

    if (_modeUbah) {
      await provider.ubah(data);
    } else {
      await provider.tambah(data);
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final merah = Theme.of(context).colorScheme.error;
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Kegiatan' : 'Tambah Kegiatan'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _judul,
              decoration: const InputDecoration(
                labelText: 'Nama kegiatan',
                hintText: 'Contoh: Salat Dhuha',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'Nama kegiatan wajib diisi';
                if (t.length < 3) return 'Minimal 3 karakter';
                return null;
              },
            ),
            const SizedBox(height: 16),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'ibadah',
                  label: Text('Ibadah'),
                  icon: Icon(Icons.mosque),
                ),
                ButtonSegment(
                  value: 'harian',
                  label: Text('Harian'),
                  icon: Icon(Icons.event_note),
                ),
              ],
              selected: {_kategori},
              onSelectionChanged: (s) => setState(() => _kategori = s.first),
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                side: BorderSide(color: _jamError ? merah : Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
              leading: const Icon(Icons.access_time),
              title: Text(_jam == null ? 'Pilih jam' : _formatJam(_jam!)),
              subtitle: _jamError
                  ? Text('Jam wajib dipilih', style: TextStyle(color: merah))
                  : null,
              onTap: _pilihJam,
            ),
            const SizedBox(height: 16),
            const Text('Hari'),
            Wrap(
              spacing: 8,
              children: List.generate(7, (i) {
                final nomor = i + 1;
                return FilterChip(
                  label: Text(_namaHari[i]),
                  selected: _hari.contains(nomor),
                  onSelected: (pilih) => setState(() {
                    pilih ? _hari.add(nomor) : _hari.remove(nomor);
                    _hariError = false;
                  }),
                );
              }),
            ),
            if (_hariError)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Pilih minimal 1 hari',
                  style: TextStyle(color: merah),
                ),
              ),
            TextButton(
              onPressed: () => setState(() {
                _hari.addAll([1, 2, 3, 4, 5, 6, 7]);
                _hariError = false;
              }),
              child: const Text('Pilih setiap hari'),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _catatan,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _simpan,
              child: Text(_modeUbah ? 'Simpan perubahan' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
