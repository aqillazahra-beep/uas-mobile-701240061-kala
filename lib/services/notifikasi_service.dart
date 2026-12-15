import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/kegiatan.dart';

class NotifikasiService {
  NotifikasiService._();
  static final NotifikasiService instance = NotifikasiService._();
  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(
      settings: const InitializationSettings(android: android),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  // Waktu berikutnya untuk hari (1=Senin..7=Minggu) dan jam tertentu
  tz.TZDateTime _berikutnya(int hari, int jam, int menit) {
    final now = tz.TZDateTime.now(tz.local);
    var t = tz.TZDateTime(tz.local, now.year, now.month, now.day, jam, menit);
    while (t.weekday != hari || !t.isAfter(now)) {
      t = t.add(const Duration(days: 1));
    }
    return t;
  }

  // Batalkan semua, lalu jadwalkan ulang dari data terbaru
  Future<void> jadwalkanUlang(List<Kegiatan> daftar) async {
    try {
      await _plugin.cancelAllPendingNotifications();
      for (final k in daftar.where((e) => e.aktif && e.id != null)) {
        final bagian = k.jam.split(':');
        final jam = int.parse(bagian[0]);
        final menit = int.parse(bagian[1]);
        for (final hari in k.hari) {
          await _plugin.zonedSchedule(
            id: k.id! * 10 + hari,
            title: k.judul,
            body: k.kategori == 'ibadah'
                ? 'Waktunya ${k.judul}'
                : 'Pengingat: ${k.judul}',
            scheduledDate: _berikutnya(hari, jam, menit),
            notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                'kala_pengingat',
                'Pengingat Kala',
                channelDescription:
                    'Pengingat jadwal ibadah dan kegiatan harian',
                importance: Importance.high,
                priority: Priority.high,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          );
        }
      }
    } catch (e) {
      // notifikasi gagal tidak boleh membuat aplikasi crash
    }
  }
}
