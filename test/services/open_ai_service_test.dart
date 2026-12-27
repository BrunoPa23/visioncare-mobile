import 'package:flutter_test/flutter_test.dart';
import 'package:visioncare_app/core/network/api_client.dart';
import 'package:visioncare_app/enums/request_type_enum.dart';
import 'package:visioncare_app/services/open_ai_service.dart';

import '../helpers/fake_http.dart';

void main() {
  FakeAdapter adapterWith(Map<String, dynamic> body) => FakeAdapter((_) => FakeResponse(200, body: body));

  OpenAiService buildService(FakeAdapter adapter) => OpenAiService(ApiClient(
        tokenStorage: InMemoryTokenStorage(accessToken: 'token'),
        baseUrl: 'http://backend.test',
        adapter: adapter,
      ));

  const answer = {'medicamento': 'Paracetamol', 'tipo': 'que_es', 'contenido': 'Analgésico'};

  test('recorta el texto al maximo que acepta el backend', () async {
    final adapter = adapterWith(answer);

    final result = await buildService(adapter).generateInformation(RequestTypeEnum.queEs, 'PARACETAMOL ${'a' * 5000}');

    expect(result.name, 'Paracetamol');
    final sent = adapter.requests.single.data['texto'] as String;
    expect(sent, startsWith('PARACETAMOL'));
    expect(sent.length, OpenAiService.maxTextLength);
  });

  test('sin fecha de vencimiento la deja en null en vez de guardar un texto', () async {
    final result = await buildService(adapterWith(answer)).generateInformation(RequestTypeEnum.queEs, 'PARACETAMOL');

    expect(result.expirationDate, isNull);
    expect(result.toJson()['expirationDate'], isNull);
  });

  test('envia completo un texto que esta dentro del limite', () async {
    final adapter = adapterWith(answer);

    await buildService(adapter).generateInformation(RequestTypeEnum.queEs, 'PARACETAMOL 500 mg');

    expect(adapter.requests.single.data, {'tipo': 'que_es', 'texto': 'PARACETAMOL 500 mg'});
  });
}
