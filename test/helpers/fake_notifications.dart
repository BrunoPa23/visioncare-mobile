import 'package:timezone/timezone.dart' as tz;
import 'package:visioncare_app/services/notification_service.dart';

/// Notificaciones falsas: registra lo que la app pide en lugar de llamar al plugin nativo.
class FakeNotificationService extends NotificationService {
  final List<String> scheduledForMedicine = [];
  final List<String> cancelledMedicines = [];
  int cancelAllCalls = 0;
  bool permissionGranted = true;

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> scheduleNotification({
    required String id,
    required String medicineId,
    required String title,
    required String body,
    required tz.TZDateTime scheduledTimeTZ,
  }) async =>
      scheduledForMedicine.add(medicineId);

  @override
  Future<void> cancelAll() async => cancelAllCalls++;

  @override
  Future<void> cancelForMedicine(String medicineId) async => cancelledMedicines.add(medicineId);
}
