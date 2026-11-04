import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;


final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw UnimplementedError(); // se inyecta desde main
});

class NotificationService {
  final FlutterLocalNotificationsPlugin notificationsPPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/logo_app_notification');
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings();

    const InitializationSettings initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await notificationsPPlugin.initialize(initializationSettings);
    debugPrint("✅ NotificationService inicializado");
    
  }

  /// Pide permiso para mostrar notificaciones. En Android 13+ es obligatorio pedirlo en
  /// tiempo de ejecucion: sin el, los recordatorios se programan pero nunca aparecen.
  /// Si ya estaba concedido no muestra ningun dialogo.
  Future<bool> requestPermission() async {
    final android = notificationsPPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;

    final ios = notificationsPPlugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) return await ios.requestPermissions(alert: true, badge: true, sound: true) ?? false;

    return true;
  }

  Future<void> scheduleNotification({
    required String id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledTimeTZ,
  }) async {
    debugPrint("Scheduling notification with ID: $id, Title: $title, Body: $body, Time: $scheduledTimeTZ");
    await notificationsPPlugin.zonedSchedule(
      id.hashCode,
      title,
      body,
      scheduledTimeTZ,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'med_reminders',
          'Recordatorios de medicación', 
          channelDescription: 'Notificaciones que te recuerdan tomar tu medicación',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    debugPrint("Notification scheduled with ID: ${id.hashCode} created");
  }
}
