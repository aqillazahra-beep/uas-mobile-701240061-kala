import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/kegiatan.dart';
import '../models/riwayat.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();
  Database? _db;

  Future<Database> get _database async => _db ??= await _init();

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'kala.db');
    return openDatabase(
      path,
      version: 1,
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
            aktif INTEGER NOT NULL DEFAULT 1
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
    );
  }

  // ---- Kegiatan (CRUD) ----
  Future<int> tambahKegiatan(Kegiatan k) async =>
      (await _database).insert('kegiatan', k.toMap()..remove('id'));

  Future<List<Kegiatan>> ambilKegiatan() async {
    final rows = await (await _database).query('kegiatan', orderBy: 'jam ASC');
    return rows.map(Kegiatan.fromMap).toList();
  }

  Future<int> ubahKegiatan(Kegiatan k) async => (await _database).update(
    'kegiatan',
    k.toMap(),
    where: 'id = ?',
    whereArgs: [k.id],
  );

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
