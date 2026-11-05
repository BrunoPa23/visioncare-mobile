import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;


final notificationServiceProvider = Provider<NotificationService>((ref) {
  throw UnimplementedError(); // se inyecta desde main
});

class NotificationService {
  final FlutterLocalNotificationsPlugin notificationsPPlugin = FlutterLocalNotificationsPlugin();

  /// Id de notificacion estable a partir del GUID del horario (FNV-1a de 32 bits, sin signo).
  /// `String.hashCode` no sirve: Dart no garantiza el mismo valor entre ejecuciones y el
  /// recordatorio no se podria volver a encontrar.
  static int notificationIdFor(String id) {
    var hash = 0x811c9dc5;
    for (final unit in id.toLowerCase().codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }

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
    required String medicineId,
    required String title,
    required String body,
    required tz.TZDateTime scheduledTimeTZ,
  }) async {
    debugPrint("Scheduling notification with ID: $id, Title: $title, Body: $body, Time: $scheduledTimeTZ");
    await notificationsPPlugin.zonedSchedule(
      notificationIdFor(id),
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
      // El payload permite encontrar los recordatorios de una medicina para cancelarlos
      payload: medicineId,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
    debugPrint("Notification scheduled with ID: ${notificationIdFor(id)} created");
  }

  /// Cancela todos los recordatorios del telefono.
  Future<void> cancelAll() => notificationsPPlugin.cancelAll();

  /// Cancela todos los recordatorios programados de una medicina.
  Future<void> cancelForMedicine(String medicineId) async {
    final pending = await notificationsPPlugin.pendingNotificationRequests();
    for (final request in pending.where((request) => request.payload == medicineId)) {
      await notificationsPPlugin.cancel(request.id);
    }
  }
}
