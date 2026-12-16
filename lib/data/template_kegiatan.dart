class TemplateKegiatan {
  final String judul;
  final String kategori; // 'ibadah' atau 'harian'
  final String jam; // "HH:mm"
  final List<int> hari; // 1 = Senin ... 7 = Minggu

  const TemplateKegiatan({
    required this.judul,
    required this.kategori,
    required this.jam,
    required this.hari,
  });
}

const _setiapHari = [1, 2, 3, 4, 5, 6, 7];
const _seninJumat = [1, 2, 3, 4, 5];

// Jam salat perkiraan untuk Jambi (WIB); sesuaikan dengan jadwal resmi bila perlu
const Map<String, List<TemplateKegiatan>> daftarTemplate = {
  'Salat wajib': [
    TemplateKegiatan(
      judul: 'Salat Subuh',
      kategori: 'ibadah',
      jam: '04:30',
      hari: _setiapHari,
    ),
    TemplateKegiatan(
      judul: 'Salat Zuhur',
      kategori: 'ibadah',
      jam: '12:05',
      hari: _setiapHari,
    ),
    TemplateKegiatan(
      judul: 'Salat Asar',
      kategori: 'ibadah',
      jam: '15:30',
      hari: _setiapHari,
    ),
    TemplateKegiatan(
      judul: 'Salat Magrib',
      kategori: 'ibadah',
      jam: '18:10',
      hari: _setiapHari,
    ),
    TemplateKegiatan(
      judul: 'Salat Isya',
      kategori: 'ibadah',
      jam: '19:25',
      hari: _setiapHari,
    ),
  ],
  'Ibadah sunnah': [
    TemplateKegiatan(
      judul: 'Salat Tahajud',
      kategori: 'ibadah',
      jam: '03:30',
      hari: _setiapHari,
    ),
    TemplateKegiatan(
      judul: 'Zikir pagi',
      kategori: 'ibadah',
      jam: '05:00',
      hari: _setiapHari,
    ),
    TemplateKegiatan(
      judul: 'Salat Dhuha',
      kategori: 'ibadah',
      jam: '08:00',
      hari: _setiapHari,
    ),
    TemplateKegiatan(
      judul: 'Zikir petang',
      kategori: 'ibadah',
      jam: '16:30',
      hari: _setiapHari,
    ),
    TemplateKegiatan(
      judul: "Tilawah Al-Qur'an",
      kategori: 'ibadah',
      jam: '18:30',
      hari: _setiapHari,
    ),
    TemplateKegiatan(
      judul: 'Puasa Senin-Kamis',
      kategori: 'ibadah',
      jam: '04:00',
      hari: [1, 4],
    ),
    TemplateKegiatan(
      judul: 'Salat Jumat',
      kategori: 'ibadah',
      jam: '11:30',
      hari: [5],
    ),
  ],
  'Kegiatan harian': [
    TemplateKegiatan(
      judul: 'Olahraga pagi',
      kategori: 'harian',
      jam: '06:00',
      hari: _setiapHari,
    ),
    TemplateKegiatan(
      judul: 'Minum air putih',
      kategori: 'harian',
      jam: '10:00',
      hari: _setiapHari,
    ),
    TemplateKegiatan(
      judul: 'Belajar / kerjakan tugas',
      kategori: 'harian',
      jam: '20:00',
      hari: _seninJumat,
    ),
    TemplateKegiatan(
      judul: 'Review jadwal besok',
      kategori: 'harian',
      jam: '21:30',
      hari: _setiapHari,
    ),
    TemplateKegiatan(
      judul: 'Tidur',
      kategori: 'harian',
      jam: '22:00',
      hari: _setiapHari,
    ),
  ],
};
