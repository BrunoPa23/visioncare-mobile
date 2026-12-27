import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:visioncare_app/presentation/notifications/reminder_schedule.dart';

void main() {
  late tz.Location lima;
  late tz.Location madrid;

  setUpAll(() {
    tzdata.initializeTimeZones();
    lima = tz.getLocation('America/Lima');
    madrid = tz.getLocation('Europe/Madrid');
  });

  group('nextInstanceOfWeekday', () {
    // Lunes 2 de noviembre de 2026, 10:00
    tz.TZDateTime monday() => tz.TZDateTime(lima, 2026, 11, 2, 10);

    test('si hoy es el dia y la hora aun no pasa, es hoy', () {
      final date = nextInstanceOfWeekday(DateTime.monday, const TimeOfDay(hour: 15, minute: 30), monday());

      expect(date, tz.TZDateTime(lima, 2026, 11, 2, 15, 30));
    });

    test('si la hora ya paso, es la semana siguiente', () {
      final date = nextInstanceOfWeekday(DateTime.monday, const TimeOfDay(hour: 8, minute: 0), monday());

      expect(date, tz.TZDateTime(lima, 2026, 11, 9, 8));
    });

    test('si es justo ahora, es la semana siguiente porque el aviso debe quedar en el futuro', () {
      final date = nextInstanceOfWeekday(DateTime.monday, const TimeOfDay(hour: 10, minute: 0), monday());

      expect(date, tz.TZDateTime(lima, 2026, 11, 9, 10));
    });

    test('avanza hasta el dia pedido y cruza de mes', () {
      final lastDayOfMonth = tz.TZDateTime(lima, 2026, 11, 30, 10);

      final date = nextInstanceOfWeekday(DateTime.wednesday, const TimeOfDay(hour: 9, minute: 0), lastDayOfMonth);

      expect(date, tz.TZDateTime(lima, 2026, 12, 2, 9));
    });

    test('mantiene la hora aunque en medio haya un cambio de horario', () {
      // En Madrid el domingo 29 de marzo de 2026 se adelanta el reloj
      final saturday = tz.TZDateTime(madrid, 2026, 3, 28, 10);

      final date = nextInstanceOfWeekday(DateTime.monday, const TimeOfDay(hour: 8, minute: 0), saturday);

      expect(date, tz.TZDateTime(madrid, 2026, 3, 30, 8));
      expect(date.hour, 8);
    });
  });

  group('intervalTimes', () {
    List<int> hours(int fromHour, int interval) =>
        intervalTimes(tz.TZDateTime(lima, 2026, 11, 2, fromHour, 45), interval).map((time) => time.hour).toList();

    test('reparte las tomas del dia desde la hora actual', () {
      expect(hours(9, 6), [9, 15, 21, 3]);
      expect(hours(8, 12), [8, 20]);
      expect(hours(0, 4), [0, 4, 8, 12, 16, 20]);
    });

    test('pasa de medianoche sin salirse del dia', () {
      expect(hours(22, 8), [22, 6, 14]);
    });

    test('siempre empieza en la hora en punto', () {
      final times = intervalTimes(tz.TZDateTime(lima, 2026, 11, 2, 9, 45), 8);

      expect(times.every((time) => time.minute == 0), isTrue);
    });
  });
}
