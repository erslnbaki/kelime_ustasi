import 'dart:math';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int dailyWordNotificationId = 1;
  static const int giftBoxNotificationId = 2;
  static const int streakReminderId = 3;
  static const int comeBackId = 4;
  static const int leagueReminderId = 5;
  static const int inactivityId = 6;

  static const String _channelId = 'kelime_ustasi_channel';
  static const String _channelName = 'Kelime Ustası Bildirimleri';
  static const String _channelDescription = 'Günlük hatırlatmalar';

  // Bildirim mesajlari — her seferinde farkli mesaj
  static const List<String> _dailyWordMessages = [
    'Bugunku kelimeyi buldun mu?',
    'Gunun kelimesi seni bekliyor!',
    'Kelime ustasi, bugunun meydan okumasi hazir!',
    'Gunluk kelime meydan okumasini kacirma!',
    'Bugunun kelimesini tahmin edebilir misin?',
  ];

  static const List<String> _comeBackMessages = [
    'Seni ozledik! Bir oyun oyna, altinlarini katla!',
    'Hediye kutun hazir, gel al!',
    'Yeni kelimeler seni bekliyor!',
    'Ligde rakiplerin puan topluyor, sen de gel!',
    'Bir reklam izle, 25 altin kazan!',
  ];

  static const List<String> _streakMessages = [
    'Streak\'in kirilmak uzere! Bugun oynamayi unutma!',
    'Gunluk serin devam etsin, simdi oyna!',
    'Streak bonusuna az kaldi, vazgecme!',
  ];

  static const List<String> _leagueMessages = [
    'Ligde siralaman dusebilir, puan topla!',
    'Haftalik lig yarisinda geride kaliyorsun!',
    'Rakiplerin yukseliyor, sen de oyna!',
  ];

  Future<void> initialize() async {
    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings);

    // Android 13+ izin iste
    await _requestPermission();
  }

  Future<void> _requestPermission() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      await android.requestNotificationsPermission();
    }
  }

  String _randomMessage(List<String> messages) {
    return messages[Random().nextInt(messages.length)];
  }

  tz.TZDateTime _nextTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> scheduleDailyNotifications() async {
    await cancelAllNotifications();

    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    // 09:00 — Gunun Kelimesi
    await _plugin.zonedSchedule(
      dailyWordNotificationId,
      'Gunun Kelimesi',
      _randomMessage(_dailyWordMessages),
      _nextTime(9, 0),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    // 09:05 — Hediye Kutusu
    await _plugin.zonedSchedule(
      giftBoxNotificationId,
      'Gunluk Hediye',
      'Gunluk hediye kutun hazir!',
      _nextTime(9, 5),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    // 14:00 — Geri gel bildirimi
    await _plugin.zonedSchedule(
      comeBackId,
      'Kelime Ustasi',
      _randomMessage(_comeBackMessages),
      _nextTime(14, 0),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    // 19:00 — Lig hatirlatmasi
    await _plugin.zonedSchedule(
      leagueReminderId,
      'Lig Yarisi',
      _randomMessage(_leagueMessages),
      _nextTime(19, 0),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    // 20:00 — Streak hatirlatmasi
    await _plugin.zonedSchedule(
      streakReminderId,
      'Streak Uyarisi',
      _randomMessage(_streakMessages),
      _nextTime(20, 0),
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }
}
