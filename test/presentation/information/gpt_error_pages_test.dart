import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visioncare_app/core/network/api_client.dart';
import 'package:visioncare_app/presentation/information/view/instructions_page.dart';
import 'package:visioncare_app/presentation/information/view/side_effects_page.dart';
import 'package:visioncare_app/presentation/information/view/warnings_page.dart';
import 'package:visioncare_app/services/open_ai_service.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/fake_tts.dart';
import '../../helpers/test_fonts.dart';

void main() {
  setUp(useBundledGoogleFonts);

  Future<void> pump(WidgetTester tester, Widget page, FakeResponse response) async {
    SharedPreferences.setMockInitialValues({});
    final api = ApiClient(
      tokenStorage: InMemoryTokenStorage(accessToken: 'token'),
      baseUrl: 'http://backend.test',
      adapter: FakeAdapter((_) => response),
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [
        ttsOverride(FakeTtsViewModel()),
        openAiServiceProvider.overrideWithValue(OpenAiService(api)),
      ],
      child: MaterialApp(home: page),
    ));
    await tester.pumpAndSettle();
  }

  const tooManyRequests = FakeResponse(429, body: {'title': 'Demasiadas peticiones', 'status': 429});
  // Respuesta valida de GPT pero sin la lista que pide la pantalla
  const withoutList = FakeResponse(200, body: {'medicamento': 'Ibuprofeno', 'tipo': 'desconocido'});

  final pages = <String, (Widget, String)>{
    'efectos secundarios': (
      const SideEffectsPage(searchQuery: 'Ibuprofeno'),
      'No se pudieron cargar los efectos secundarios',
    ),
    'advertencias': (
      const WarningsPage(searchQuery: 'Ibuprofeno'),
      'No se pudieron cargar las advertencias',
    ),
    'instrucciones': (
      const InstructionsPage(searchQuery: 'Ibuprofeno'),
      'No se pudieron cargar las instrucciones',
    ),
  };

  pages.forEach((name, entry) {
    final (page, message) = entry;

    testWidgets('$name: si GPT falla muestra el error en vez de caerse', (tester) async {
      await pump(tester, page, tooManyRequests);

      expect(tester.takeException(), isNull);
      expect(find.textContaining(message), findsOneWidget);
    });

    testWidgets('$name: si GPT no trae la lista muestra la pantalla sin caerse', (tester) async {
      await pump(tester, page, withoutList);

      expect(tester.takeException(), isNull);
      expect(find.text('IBUPROFENO'), findsOneWidget);
    });
  });
}
