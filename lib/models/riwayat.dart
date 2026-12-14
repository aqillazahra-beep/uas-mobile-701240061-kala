// Satu baris = kegiatan X sudah selesai pada tanggal Y
class Riwayat {
  final int? id;
  final int kegiatanId;
  final String tanggal; // format "yyyy-MM-dd"

  Riwayat({this.id, required this.kegiatanId, required this.tanggal});

  Map<String, dynamic> toMap() => {
    'id': id,
    'kegiatan_id': kegiatanId,
    'tanggal': tanggal,
  };

  factory Riwayat.fromMap(Map<String, dynamic> m) => Riwayat(
    id: m['id'] as int?,
    kegiatanId: m['kegiatan_id'] as int,
    tanggal: m['tanggal'] as String,
  );
}
