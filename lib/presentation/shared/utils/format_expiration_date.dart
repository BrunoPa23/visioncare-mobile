final _isoDate = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// El backend devuelve la fecha como 2027-12-31; se muestra y se lee en voz alta como 31/12/2027.
/// El asistente puede responder otro formato (12/2027), que se deja igual. Devuelve null si no hay fecha.
String? formatExpirationDate(String? date) {
  final text = date?.trim() ?? '';
  if (text.isEmpty) return null;
  final match = _isoDate.firstMatch(text);
  return match == null ? text : '${match[3]}/${match[2]}/${match[1]}';
}
