
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class DailyReminderService {
  DailyReminderService._();

  static final instance = DailyReminderService._();

  final _notifications = FlutterLocalNotificationsPlugin();

  VoidCallback? onOpenRandomRecipe;
  bool openedFromNotification = false;

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_recipe',
      'Рецепт на денот',
      channelDescription: 'Дневен потсетник за случаен рецепт',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;

    tz.initializeTimeZones();
    final deviceTimezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(deviceTimezone.identifier));

    await _notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: (_) {
        onOpenRandomRecipe?.call();
      },
    );

    final launchDetails =
    await _notifications.getNotificationAppLaunchDetails();
    openedFromNotification =
        launchDetails?.didNotificationLaunchApp ?? false;

    final allowed = await _notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    if (allowed == false) return;
    await scheduleDaily();
  }

  Future<void> scheduleDaily() async {
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, 9);

    if (!next.isAfter(now)) {
      next = tz.TZDateTime(tz.local, now.year, now.month, now.day + 1, 9);
    }

    await _notifications.cancel(id: 100);
    await _notifications.zonedSchedule(
      id: 100,
      title: 'Рецепт на денот',
      body: 'Отвори ја апликацијата и откриј случаен рецепт!',
      scheduledDate: next,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

}