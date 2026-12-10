import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'prayer_service.dart';
import 'storage_service.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    final offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
    final match = tz.timeZoneDatabase.locations.values.where(
      (loc) => loc.currentTimeZone.offset == offsetMs,
    );
    tz.setLocalLocation(
      match.isNotEmpty ? match.first : tz.getLocation('Africa/Mogadishu'),
    );

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
    );

    _initialized = true;
  }

  Future<bool> requestNotificationPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      return await androidPlugin.requestNotificationsPermission() ?? true;
    }
    final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosPlugin != null) {
      return await iosPlugin.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          true;
    }
    final macPlugin = _plugin.resolvePlatformSpecificImplementation<
        MacOSFlutterLocalNotificationsPlugin>();
    if (macPlugin != null) {
      return await macPlugin.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          true;
    }
    return true;
  }

  Future<void> rescheduleAllFromSettings() async {
    await _plugin.cancelAll();
    final storage = StorageService.instance;

    if (storage.adanNotifEnabled) {
      await _scheduleDailyPrayers();
    }
    if (storage.adhkarNotifEnabled) {
      await _scheduleDailyAt(
        id: 201,
        hour: 5,
        minute: 30,
        title: 'Adkaarta Subaxda',
        body:
            'Waqtigii Adkaarta Subaxda (Sabax) waa la gaadhay. Ku bilow maalintaada xusuusta Allah.',
      );
      await _scheduleDailyAt(
        id: 202,
        hour: 17,
        minute: 30,
        title: 'Adkaarta Fiidka',
        body:
            'Waqtigii Adkaarta Fiidka (Masaa) waa la gaadhay. Ilaali naftaada Adkaarta.',
      );
    }
    if (storage.challengeNotifEnabled) {
      await _scheduleDailyAt(
        id: 301,
        hour: 20,
        minute: 0,
        title: '90 Maalin Challenge',
        body:
            'Ha ilaawin inaad calaamadayso caadooyinkaaga wanaagsan ee maanta!',
      );
    }
  }

  Future<void> _scheduleDailyPrayers() async {
    final now = DateTime.now();
    for (var day = 0; day < 30; day++) {
      final date = DateTime(now.year, now.month, now.day + day);
      final entries = PrayerService.instance
          .getEntries(date)
          .where((e) => e.isAdhanPrayer)
          .toList();
      for (var i = 0; i < entries.length; i++) {
        final prayer = entries[i];
        await _scheduleAt(
          id: 1000 + day * 10 + i,
          time: prayer.time,
          title: 'Waqtiga Salaadda ${prayer.name}',
          body:
              'Aadaanka ${prayer.name} waa la gaadhay (${PrayerService.instance.getCurrentCity().name}).',
        );
      }
    }
  }

  Future<void> _scheduleAt({
    required int id,
    required DateTime time,
    required String title,
    required String body,
  }) async {
    if (!time.isAfter(DateTime.now())) return;
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(time, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'jabra_daily_channel',
          'Jabra Islamic Reminders',
          channelDescription:
              'Adan, Adkaar Sabax & Masaa, and Challenge reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> _scheduleDailyAt({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'jabra_daily_channel',
          'Jabra Islamic Reminders',
          channelDescription:
              'Adan, Adkaar Sabax & Masaa, and Challenge reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> showTestNotification() async {
    if (!await requestNotificationPermission()) return;
    await _plugin.show(
      999,
      'JABRA ISLAMIC APP',
      'Ogeysiisyadu si sax ah ayay u shaqaynayaan! Assalaamu Calaykum.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'jabra_daily_channel',
          'Jabra Islamic Reminders',
          channelDescription:
              'Adan, Adkaar Sabax & Masaa, and Challenge reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
