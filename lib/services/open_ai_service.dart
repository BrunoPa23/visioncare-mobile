import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visioncare_app/core/network/api_client.dart';
import 'package:visioncare_app/core/network/api_exception.dart';
import 'package:visioncare_app/enums/request_type_enum.dart';
import 'package:visioncare_app/models/medicines.dart';

final openAiServiceProvider = Provider<OpenAiService>((ref) {
  return OpenAiService(ref.watch(apiClientProvider));
});

/// Para las pantallas que muestran una lista: el resultado 'Error' de [OpenAiService]
/// se convierte en una excepcion, para que la pantalla muestre su estado de error en vez de
/// leer una lista que vino en null.
Medicines requireInformation(Medicines medicine) {
  if (medicine.name == 'Error') {
    throw ApiException(medicine.description ?? 'No se pudo obtener información.');
  }
  return medicine;
}

/// Mensaje que se muestra cuando falla la carga de una seccion de informacion.
String informationErrorMessage(Object error, String section) {
  final reason = error is ApiException ? ' ${error.message}' : '';
  return 'No se pudieron cargar $section.$reason';
}

class OpenAiService {
  static const path = '/vc/v1/gpt/test';

  /// El backend rechaza con 400 los textos mas largos (GptRequest.MaxTexto).
  static const maxTextLength = 2000;

  final ApiClient _api;

  OpenAiService(this._api);

  /// Pide al backend que interprete el texto del medicamento. Si falla devuelve un
  /// medicamento con nombre 'Error' y el motivo legible en la descripcion.
  Future<Medicines> generateInformation(RequestTypeEnum type, String texto) async {
    // El OCR de un prospecto puede superar el limite; el nombre del medicamento esta al principio
    final limited = texto.length > maxTextLength ? texto.substring(0, maxTextLength) : texto;
    try {
      final response = await _api.post(path, data: {'tipo': type.typeName, 'texto': limited});
      final Map<String, dynamic> data = response.data;

      final medicines = Medicines(
        name: data['medicamento'] ?? 'Error',
        // null si no se encontro: el backend guarda una fecha, no un texto
        expirationDate: data['expirationDate'],
      );

      switch (data['tipo']) {
        case 'que_es':
          medicines.description = data['contenido'] ?? '';
        case 'efectos_secundarios':
          medicines.sideEffects = List<String>.from(data['contenido'] ?? []);
        case 'instrucciones':
          medicines.instructions = List<String>.from(data['contenido'] ?? []);
        case 'advertencias':
          medicines.warnings = List<String>.from(data['contenido'] ?? []);
      }
      return medicines;
    } on ApiException catch (e) {
      debugPrint('No se pudo obtener la informacion: ${e.statusCode} ${e.message}');
      return Medicines(name: 'Error', description: 'No se pudo obtener información. ${e.message}');
    } catch (e) {
      debugPrint('Respuesta inesperada del backend: $e');
      return Medicines(name: 'Error', description: 'No se pudo obtener información');
    }
  }
}
