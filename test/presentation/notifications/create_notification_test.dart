import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:visioncare_app/core/network/api_client.dart';
import 'package:visioncare_app/core/time/local_time_zone.dart';
import 'package:visioncare_app/presentation/notifications/viewmodel/notifications_viewmodel.dart';
import 'package:visioncare_app/services/medication_service.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/fake_notifications.dart';

void main() {
  late FakeNotificationService notifications;
  late NotificationsViewModel viewModel;
  late FakeAdapter adapter;
  late int timesCreated;

  /// [failFromTime]: a partir de ese horario el backend responde 500.
  void buildViewModel({int? failFromTime}) {
    timesCreated = 0;
    adapter = FakeAdapter((options) {
      if (options.method == 'DELETE') return const FakeResponse(200);
      if (options.path == '/api/medicine') return const FakeResponse(200, body: {'id': 'medicina-1'});
      timesCreated++;
      if (failFromTime != null && timesCreated >= failFromTime) return const FakeResponse(500);
      return FakeResponse(200, body: {'id': 'horario-$timesCreated'});
    });
    final api = ApiClient(
      tokenStorage: InMemoryTokenStorage(accessToken: 'token'),
      baseUrl: 'http://backend.test',
      adapter: adapter,
    );
    viewModel = NotificationsViewModel(notifications, MedicationService(api))
      ..selectedType = TypeTimeNotification.specificTime
      ..selectedDays = ['Lunes', 'Martes']
      ..medicationNameController.text = 'Ibuprofeno';
  }

  setUp(() async {
    await configureLocalTimeZone(() async => 'America/Lima');
    FlutterSecureStorage.setMockInitialValues({'UserId': 'usuario-1'});
    notifications = FakeNotificationService();
  });

  Future<void> pumpAndTapSave(WidgetTester tester, {int taps = 1}) async {
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => Consumer(
          builder: (context, ref, _) => TextButton(
            onPressed: () {
              for (var i = 0; i < taps; i++) {
                viewModel.createNotification(context, ref);
              }
            },
            child: const Text('GUARDAR'),
          ),
        ),
      ),
      GoRoute(path: '/notifications/created', builder: (_, _) => const Text('CREADO')),
    ]);
    await tester.pumpWidget(ProviderScope(child: MaterialApp.router(routerConfig: router)));
    await tester.tap(find.text('GUARDAR'));
    // El guardado corre en el reloj falso del test, pero Dio y el almacenamiento usan
    // trabajo asincrono real: hay que alternar los dos hasta que termine
    for (var i = 0; i < 200 && viewModel.isLoading == true; i++) {
      await tester.pump(const Duration(milliseconds: 1));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1)));
    }
    await tester.pump();
  }

  Iterable<String> requests(String method) =>
      adapter.requests.where((r) => r.method == method).map((r) => r.path);

  testWidgets('crea la medicina, sus horarios y sus avisos', (tester) async {
    buildViewModel();

    await pumpAndTapSave(tester);

    expect(requests('POST').where((p) => p == '/api/medicine'), hasLength(1));
    expect(notifications.scheduledForMedicine, ['medicina-1', 'medicina-1']);
    expect(viewModel.isError, isFalse);
    expect(requests('DELETE'), isEmpty);
  });

  testWidgets('un doble toque crea la medicina una sola vez', (tester) async {
    buildViewModel();

    await pumpAndTapSave(tester, taps: 2);

    expect(requests('POST').where((p) => p == '/api/medicine'), hasLength(1));
  });

  testWidgets('si falla un horario deshace la medicina y sus avisos', (tester) async {
    buildViewModel(failFromTime: 2);

    await pumpAndTapSave(tester);

    expect(viewModel.isError, isTrue);
    expect(viewModel.isLoading, isFalse);
    expect(requests('DELETE'), ['/api/medicine/medicina-1']);
    expect(notifications.cancelledMedicines, ['medicina-1']);
  });
}
