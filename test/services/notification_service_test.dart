import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visioncare_app/services/notification_service.dart';

void main() {
  const guid = '3f2504e0-4f89-11d3-9a0c-0305e82c3301';

  test('usa alarmas exactas solo si el telefono las permite', () {
    expect(NotificationService.scheduleModeFor(canScheduleExact: true), AndroidScheduleMode.exactAllowWhileIdle);
    expect(NotificationService.scheduleModeFor(canScheduleExact: false), AndroidScheduleMode.inexactAllowWhileIdle);
  });

  test('notificationIdFor usa FNV-1a de 32 bits sin el bit de signo', () {
    // Vector de referencia de FNV-1a: 'a' => 0xE40C292C
    expect(NotificationService.notificationIdFor('a'), 0x640C292C);
  });

  test('notificationIdFor da el mismo id para el mismo GUID, sin importar las mayusculas', () {
    expect(NotificationService.notificationIdFor(guid), NotificationService.notificationIdFor(guid));
    expect(NotificationService.notificationIdFor(guid.toUpperCase()), NotificationService.notificationIdFor(guid));
  });

  test('notificationIdFor siempre cabe en el int positivo de 32 bits que exige Android', () {
    for (var i = 0; i < 1000; i++) {
      final id = NotificationService.notificationIdFor('$guid-$i');
      expect(id, inInclusiveRange(0, 0x7fffffff));
    }
  });
}
