import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/kegiatan.dart';
import '../models/riwayat.dart';
import '../services/database_service.dart';
import '../services/notifikasi_service.dart';

class KegiatanProvider extends ChangeNotifier {
  final _db = DatabaseService.instance;
  final _fmt = DateFormat('yyyy-MM-dd');

  List<Kegiatan> _kegiatan = [];
  List<Riwayat> _riwayat = [];
  bool _isLoading = false;
  String? _error;

  List<Kegiatan> get semuaKegiatan => _kegiatan;
  List<Riwayat> get riwayat => _riwayat;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Muat awal (menampilkan loading)
  Future<void> muat() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    await _ambilData();
    await NotifikasiService.instance.jadwalkanUlang(_kegiatan);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _ambilData() async {
    try {
      _kegiatan = await _db.ambilKegiatan();
      _riwayat = await _db.ambilRiwayat();
      _error = null;
    } catch (e) {
      _error = 'Gagal memuat data: $e';
    }
  }

  Future<void> _jalankan(
    Future<void> Function() aksi, {
    bool jadwalUlang = false,
  }) async {
    try {
      await aksi();
      await _ambilData();
      if (jadwalUlang) {
        await NotifikasiService.instance.jadwalkanUlang(_kegiatan);
      }
    } catch (e) {
      _error = 'Terjadi kesalahan: $e';
    }
    notifyListeners();
  }

  Future<void> tambah(Kegiatan k) =>
      _jalankan(() => _db.tambahKegiatan(k), jadwalUlang: true);
  Future<void> ubah(Kegiatan k) =>
      _jalankan(() => _db.ubahKegiatan(k), jadwalUlang: true);
  Future<void> hapus(int id) =>
      _jalankan(() => _db.hapusKegiatan(id), jadwalUlang: true);

  // Tambah beberapa kegiatan sekaligus, notifikasi dijadwalkan sekali saja
  Future<int> tambahBanyak(List<Kegiatan> daftar) async {
    var berhasil = 0;
    try {
      for (final k in daftar) {
        await _db.tambahKegiatan(k);
        berhasil++;
      }
      await _ambilData();
      await NotifikasiService.instance.jadwalkanUlang(_kegiatan);
    } catch (e) {
      _error = 'Terjadi kesalahan: $e';
    }
    notifyListeners();
    return berhasil;
  }

  // Jadwal untuk satu tanggal, urut jam (hanya kegiatan yang sudah ada pada tanggal itu)
  List<Kegiatan> kegiatanPadaTanggal(DateTime t) {
    final tgl = _fmt.format(t);
    final list = _kegiatan
        .where(
          (k) =>
              k.aktif &&
              k.hari.contains(t.weekday) &&
              (k.dibuat.isEmpty || k.dibuat.compareTo(tgl) <= 0),
        )
        .toList();
    list.sort((a, b) => a.jam.compareTo(b.jam));
    return list;
  }

  bool isSelesai(int kegiatanId, DateTime t) {
    final tgl = _fmt.format(t);
    return _riwayat.any((r) => r.kegiatanId == kegiatanId && r.tanggal == tgl);
  }

  Future<void> toggleSelesai(int kegiatanId, DateTime t) {
    final tgl = _fmt.format(t);
    return _jalankan(
      () => isSelesai(kegiatanId, t)
          ? _db.batalSelesai(kegiatanId, tgl)
          : _db.tandaiSelesai(kegiatanId, tgl),
    );
  }

  // Persentase selesai pada satu tanggal (untuk ringkasan)
  double progres(DateTime t) {
    final jadwal = kegiatanPadaTanggal(t);
    if (jadwal.isEmpty) return 0;
    final selesai = jadwal.where((k) => isSelesai(k.id!, t)).length;
    return selesai / jadwal.length;
  }
}
