import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart';

/// Proxima vez, estrictamente despues de [now], en que cae [weekday] a la hora [time].
///
/// La fecha se arma por calendario y no sumando 24 horas: en los cambios de horario un dia no
/// dura 24 horas y el recordatorio se correria una hora.
TZDateTime nextInstanceOfWeekday(int weekday, TimeOfDay time, TZDateTime now) {
  for (var offset = 0; ; offset++) {
    final candidate = TZDateTime(now.location, now.year, now.month, now.day + offset, time.hour, time.minute);
    if (candidate.weekday == weekday && candidate.isAfter(now)) return candidate;
  }
}

/// Horas del dia de un recordatorio cada [intervalHours] horas, contando desde la hora de [now].
List<TimeOfDay> intervalTimes(TZDateTime now, int intervalHours) => [
      for (var i = 0; i < 24; i += intervalHours) TimeOfDay(hour: (now.hour + i) % 24, minute: 0),
    ];
