import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:intl/intl.dart';
import '../models/case_model.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(settings);

    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  /// جدولة التنبيه في اليوم السابق لموعد الجلسة الساعة 4:00 مساءً (16:00)
  Future<void> scheduleDayBeforeHearingAt4PM(CaseModel caseItem) async {
    final targetDate = caseItem.nextHearingDate ?? caseItem.hearingDate;
    final dayBefore = targetDate.subtract(const Duration(days: 1));
    final scheduledDate = DateTime(dayBefore.year, dayBefore.month, dayBefore.day, 16, 0);

    if (scheduledDate.isBefore(DateTime.now())) return;

    final notifId = (caseItem.id ?? caseItem.caseNumber.hashCode).abs() % 100000;
    final formattedDate = DateFormat('yyyy/MM/dd').format(targetDate);

    const androidDetails = AndroidNotificationDetails(
      'hearings_channel',
      'تنبيهات الجلسات',
      channelDescription: 'تنبيه يومي قبل الجلسة بيوم الساعة 4 عصراً',
      importance: Importance.max,
      priority: Priority.high,
    );

    await _plugin.zonedSchedule(
      notifId,
      'تذكير بجلسة غداً - قضية رقم ${caseItem.caseNumber}',
      'المحكمة: ${caseItem.courtName} | موعد الجلسة: $formattedDate | الأطراف: ${caseItem.plaintiff} ضد ${caseItem.defendant}',
      tz.TZDateTime.from(scheduledDate, tz.local),
      const NotificationDetails(android: androidDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
