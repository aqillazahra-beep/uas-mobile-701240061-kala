import 'package:flutter_test/flutter_test.dart';
import 'package:kala/models/kegiatan.dart';

void main() {
  group('Model Kegiatan', () {
    test('toMap dan fromMap saling konsisten', () {
      final asli = Kegiatan(
        id: 1,
        judul: 'Salat Dhuha',
        kategori: 'ibadah',
        jam: '08:00',
        hari: [1, 3, 5],
        catatan: 'Dua rakaat',
        aktif: true,
      );

      final hasil = Kegiatan.fromMap(asli.toMap());

      expect(hasil.id, 1);
      expect(hasil.judul, 'Salat Dhuha');
      expect(hasil.kategori, 'ibadah');
      expect(hasil.jam, '08:00');
      expect(hasil.hari, [1, 3, 5]);
      expect(hasil.catatan, 'Dua rakaat');
      expect(hasil.aktif, true);
    });

    test('kegiatan nonaktif tersimpan sebagai 0', () {
      final k = Kegiatan(
        judul: 'Tilawah',
        kategori: 'ibadah',
        jam: '18:30',
        hari: [1, 2, 3, 4, 5, 6, 7],
        aktif: false,
      );

      expect(k.toMap()['aktif'], 0);
    });
  });
}
