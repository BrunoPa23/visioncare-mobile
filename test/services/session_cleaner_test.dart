import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visioncare_app/models/medicines.dart';
import 'package:visioncare_app/presentation/shared/viewmodel/medicine_provider.dart';
import 'package:visioncare_app/services/notification_service.dart';
import 'package:visioncare_app/services/session_cleaner.dart';

import '../helpers/fake_notifications.dart';

void main() {
  late FakeNotificationService notifications;
  late ProviderContainer container;

  setUp(() {
    notifications = FakeNotificationService();
    container = ProviderContainer(overrides: [notificationServiceProvider.overrideWithValue(notifications)]);
    addTearDown(container.dispose);
    container.read(medicineProvider.notifier).setMedicine(Medicines(name: 'Ibuprofeno'));
  });

  test('clearMemory quita los datos del usuario sin tocar los recordatorios', () {
    container.read(sessionCleanerProvider).clearMemory();

    expect(container.read(medicineProvider), isNull);
    expect(notifications.cancelAllCalls, 0);
  });

  test('cancelReminders cancela los recordatorios del telefono', () async {
    await container.read(sessionCleanerProvider).cancelReminders();

    expect(notifications.cancelAllCalls, 1);
  });
}
