import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:visioncare_app/presentation/information/view/information_page.dart';
import 'package:visioncare_app/presentation/information/view/search_page.dart';
import 'package:visioncare_app/presentation/shared/viewmodel/speech_view_model.dart';

import '../../helpers/fake_tts.dart';
import '../../helpers/test_fonts.dart';

void main() {
  setUp(useBundledGoogleFonts);

  late FakeTtsViewModel tts;
  late List<String> searched;

  setUp(() {
    tts = FakeTtsViewModel();
    searched = [];
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpSearch(WidgetTester tester) async {
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => const SearchPage()),
      GoRoute(
        path: '/information',
        builder: (_, state) {
          searched.add((state.extra as Map)['searchQuery'] as String);
          return const Scaffold(body: Text('INFORMACION'));
        },
      ),
    ]);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        ttsOverride(tts),
        speechViewModelProvider.overrideWith((ref) => FakeSpeechViewModel()),
      ],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('BUSCAR con el texto vacio avisa y no navega', (tester) async {
    await pumpSearch(tester);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('BUSCAR'));
    await tester.pumpAndSettle();

    expect(searched, isEmpty);
    expect(find.text('INFORMACION'), findsNothing);
    expect(tts.spoken, [SearchPage.emptyQueryMessage]);
  });

  testWidgets('BUSCAR envia el texto sin espacios sobrantes', (tester) async {
    await pumpSearch(tester);

    await tester.enterText(find.byType(TextField), '  Ibuprofeno ');
    await tester.tap(find.text('BUSCAR'));
    await tester.pumpAndSettle();

    expect(searched, ['Ibuprofeno']);
  });

  testWidgets('la informacion sin busqueda ni medicina muestra un aviso en vez de fallar', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [ttsOverride(tts)],
      child: const MaterialApp(home: InformationPage(searchQuery: '')),
    ));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(InformationPage.noQueryMessage), findsOneWidget);
    expect(find.text('VOLVER'), findsOneWidget);
  });
}
