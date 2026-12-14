import 'package:flutter/material.dart';

import '../models/kegiatan.dart';

class KegiatanCard extends StatelessWidget {
  final Kegiatan kegiatan;
  final bool selesai;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  const KegiatanCard({
    super.key,
    required this.kegiatan,
    required this.selesai,
    required this.onToggle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ibadah = kegiatan.kategori == 'ibadah';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        onTap: onTap,
        leading: Checkbox(value: selesai, onChanged: (_) => onToggle()),
        title: Text(
          kegiatan.judul,
          style: TextStyle(
            decoration: selesai ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text('${kegiatan.jam} • ${ibadah ? 'Ibadah' : 'Harian'}'),
        trailing: Icon(ibadah ? Icons.mosque : Icons.event_note),
      ),
    );
  }
}
