class Kegiatan {
  final int? id;
  final String judul;
  final String kategori; // 'ibadah' atau 'harian'
  final String jam; // format "HH:mm"
  final List<int> hari; // 1 = Senin ... 7 = Minggu
  final String catatan;
  final bool aktif;
  final String dibuat; // "yyyy-MM-dd", diisi otomatis saat tambah

  Kegiatan({
    this.id,
    required this.judul,
    required this.kategori,
    required this.jam,
    required this.hari,
    this.catatan = '',
    this.aktif = true,
    this.dibuat = '',
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'judul': judul,
    'kategori': kategori,
    'jam': jam,
    'hari': hari.join(','),
    'catatan': catatan,
    'aktif': aktif ? 1 : 0,
    'dibuat': dibuat,
  };

  factory Kegiatan.fromMap(Map<String, dynamic> m) => Kegiatan(
    id: m['id'] as int?,
    judul: m['judul'] as String,
    kategori: m['kategori'] as String,
    jam: m['jam'] as String,
    hari: (m['hari'] as String)
        .split(',')
        .where((e) => e.isNotEmpty)
        .map(int.parse)
        .toList(),
    catatan: (m['catatan'] as String?) ?? '',
    aktif: (m['aktif'] as int) == 1,
    dibuat: (m['dibuat'] as String?) ?? '',
  );
}
