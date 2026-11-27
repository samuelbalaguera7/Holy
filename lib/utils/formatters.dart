// Formatos de texto en español, sin depender del paquete intl.

const _months = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

/// "30 sep 2026"
String formatDate(DateTime date) {
  final d = date.toLocal();
  return '${d.day} ${_months[d.month - 1]} ${d.year}';
}

/// "30 sep 2026, 8:05 a. m."
String formatDateTime(DateTime date) {
  final d = date.toLocal();
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  final period = d.hour < 12 ? 'a. m.' : 'p. m.';
  return '${formatDate(d)}, $hour:$minute $period';
}

/// "1 nota", "5 notas"
String notesCountLabel(int count) => count == 1 ? '1 nota' : '$count notas';

/// Días completos entre dos fechas, contando por calendario (no por horas).
int daysBetween(DateTime from, DateTime to) {
  final a = DateTime(from.year, from.month, from.day);
  final b = DateTime(to.year, to.month, to.day);
  final days = (b.difference(a).inHours / 24).round();
  return days < 0 ? 0 : days;
}

/// "hoy", "1 día", "12 días"
String daysLabel(int days) => switch (days) {
      0 => 'hoy',
      1 => '1 día',
      _ => '$days días',
    };

/// [16, 17, 18, 20] -> "16-18, 20"
String compressVerseNumbers(List<int> numbers) {
  final sorted = [...numbers]..sort();
  final parts = <String>[];
  var i = 0;
  while (i < sorted.length) {
    var j = i;
    while (j + 1 < sorted.length && sorted[j + 1] == sorted[j] + 1) {
      j++;
    }
    parts.add(i == j ? '${sorted[i]}' : '${sorted[i]}-${sorted[j]}');
    i = j + 1;
  }
  return parts.join(', ');
}

/// La fecha sin la hora (medianoche local).
DateTime dateOnly(DateTime d) {
  final l = d.toLocal();
  return DateTime(l.year, l.month, l.day);
}

/// "3:05 p. m."
String formatTime(DateTime date) {
  final d = date.toLocal();
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${d.hour < 12 ? 'a. m.' : 'p. m.'}';
}
