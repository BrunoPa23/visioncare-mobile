import 'package:flutter_test/flutter_test.dart';
import 'package:visioncare_app/presentation/shared/utils/format_expiration_date.dart';

void main() {
  test('muestra la fecha del backend con dia, mes y ano', () {
    expect(formatExpirationDate('2027-12-31'), '31/12/2027');
  });

  test('deja igual los formatos que responde el asistente', () {
    expect(formatExpirationDate('12/2027'), '12/2027');
  });

  test('sin fecha devuelve null', () {
    expect(formatExpirationDate(null), isNull);
    expect(formatExpirationDate('  '), isNull);
  });
}
