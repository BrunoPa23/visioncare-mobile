import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visioncare_app/core/network/api_client.dart';
import 'package:visioncare_app/presentation/medicines/viewmodel/medicines_view_model.dart';
import 'package:visioncare_app/services/medication_service.dart';
import 'package:visioncare_app/services/notification_service.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/fake_notifications.dart';

void main() {
  late FakeNotificationService notifications;

  setUp(() => notifications = FakeNotificationService());

  Future<WidgetRef> pumpRef(WidgetTester tester, int deleteStatus) async {
    late WidgetRef captured;
    final api = ApiClient(
      tokenStorage: InMemoryTokenStorage(accessToken: 'token'),
      baseUrl: 'http://backend.test',
      adapter: FakeAdapter((_) => FakeResponse(deleteStatus)),
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [
        medicationServiceProvider.overrideWithValue(MedicationService(api)),
        notificationServiceProvider.overrideWithValue(notifications),
      ],
      child: Consumer(builder: (_, ref, _) {
        captured = ref;
        return const SizedBox();
      }),
    ));
    return captured;
  }

  testWidgets('al borrar una medicina cancela sus recordatorios', (tester) async {
    final ref = await pumpRef(tester, 200);

    await tester.runAsync(() => deleteMedicine(ref, 'medicina-1'));

    expect(notifications.cancelledMedicines, ['medicina-1']);
  });

  testWidgets('si el backend no la borra mantiene los recordatorios', (tester) async {
    final ref = await pumpRef(tester, 500);

    await tester.runAsync(() => deleteMedicine(ref, 'medicina-1'));

    expect(notifications.cancelledMedicines, isEmpty);
  });
}
