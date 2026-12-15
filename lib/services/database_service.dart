import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/kegiatan.dart';
import '../models/riwayat.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();
  Database? _db;

  String get _hariIni => DateFormat('yyyy-MM-dd').format(DateTime.now());

  Future<Database> get _database async => _db ??= await _init();

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'kala.db');
    return openDatabase(
      path,
      version: 2,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE kegiatan(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            judul TEXT NOT NULL,
            kategori TEXT NOT NULL,
            jam TEXT NOT NULL,
            hari TEXT NOT NULL,
            catatan TEXT,
            aktif INTEGER NOT NULL DEFAULT 1,
            dibuat TEXT NOT NULL DEFAULT ''
          )''');
        await db.execute('''
          CREATE TABLE riwayat(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kegiatan_id INTEGER NOT NULL,
            tanggal TEXT NOT NULL,
            UNIQUE(kegiatan_id, tanggal),
            FOREIGN KEY(kegiatan_id) REFERENCES kegiatan(id) ON DELETE CASCADE
          )''');
      },
      // Data lama dipertahankan; kegiatan lama dianggap dibuat hari ini
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE kegiatan ADD COLUMN dibuat TEXT NOT NULL DEFAULT ''",
          );
          await db.update('kegiatan', {'dibuat': _hariIni});
        }
      },
    );
  }

  // ---- Kegiatan (CRUD) ----
  Future<int> tambahKegiatan(Kegiatan k) async {
    final map = k.toMap()..remove('id');
    if ((map['dibuat'] as String).isEmpty) map['dibuat'] = _hariIni;
    return (await _database).insert('kegiatan', map);
  }

  Future<List<Kegiatan>> ambilKegiatan() async {
    final rows = await (await _database).query('kegiatan', orderBy: 'jam ASC');
    return rows.map(Kegiatan.fromMap).toList();
  }

  Future<int> ubahKegiatan(Kegiatan k) async {
    // tanggal dibuat tidak boleh berubah saat kegiatan diubah
    final map = k.toMap()..remove('dibuat');
    return (await _database).update(
      'kegiatan',
      map,
      where: 'id = ?',
      whereArgs: [k.id],
    );
  }

  Future<int> hapusKegiatan(int id) async =>
      (await _database).delete('kegiatan', where: 'id = ?', whereArgs: [id]);

  // ---- Riwayat ----
  Future<List<Riwayat>> ambilRiwayat() async {
    final rows = await (await _database).query('riwayat');
    return rows.map(Riwayat.fromMap).toList();
  }

  Future<void> tandaiSelesai(int kegiatanId, String tanggal) async =>
      (await _database).insert(
        'riwayat',
        Riwayat(kegiatanId: kegiatanId, tanggal: tanggal).toMap()..remove('id'),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

  Future<void> batalSelesai(int kegiatanId, String tanggal) async =>
      (await _database).delete(
        'riwayat',
        where: 'kegiatan_id = ? AND tanggal = ?',
        whereArgs: [kegiatanId, tanggal],
      );
}
