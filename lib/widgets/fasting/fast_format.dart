import 'package:flutter/material.dart';

import '../../data/database/app_database.dart';
import '../../utils/formatters.dart';

/// Color con el que se marcan los días de ayuno.
const fastColor = Color(0xFFE07A2E);

/// "3 sep 2026 – 9 sep 2026" o "Desde 3 sep 2026".
String fastPeriod(Fast f) {
  final end = f.endDate;
  return end == null
      ? 'Desde ${formatDate(f.startDate)}'
      : '${formatDate(f.startDate)} – ${formatDate(end)}';
}

/// Días que dura (o lleva, si sigue abierto). Cuenta el primer y el último día.
int fastLength(Fast f) =>
    daysBetween(f.startDate, f.endDate ?? DateTime.now()) + 1;

/// ¿Está en curso hoy?
bool fastIsActive(Fast f) {
  if (f.cancelledAt != null) return false;
  final today = dateOnly(DateTime.now());
  final start = dateOnly(f.startDate);
  final end = f.endDate;
  return !today.isBefore(start) && (end == null || !today.isAfter(dateOnly(end)));
}

/// "En curso · día 5", "Día 3 de 7", "Completado · 7 días", "Programado"…
String fastStatus(Fast f) {
  final today = dateOnly(DateTime.now());
  final start = dateOnly(f.startDate);
  final planned = f.plannedDays;
  if (f.cancelledAt != null) return 'Interrumpido · ${daysLabel(fastLength(f))}';
  if (today.isBefore(start)) {
    return planned == null ? 'Programado' : 'Programado · ${daysLabel(planned)}';
  }
  final day = daysBetween(start, today) + 1;
  if (planned == null) {
    return f.endDate == null
        ? 'En curso · día $day'
        : 'Duró ${daysLabel(fastLength(f))}';
  }
  return day > planned
      ? 'Completado · ${daysLabel(planned)}'
      : 'Día $day de $planned';
}

/// Días de ayuno dentro de un mes (para marcar el calendario).
/// Un ayuno abierto se marca hasta hoy.
Set<int> fastDaysInMonth(List<Fast> fasts, DateTime month) {
  final monthStart = DateTime(month.year, month.month);
  final monthEnd = DateTime(month.year, month.month + 1);
  final today = dateOnly(DateTime.now());
  final days = <int>{};
  for (final f in fasts) {
    final start = dateOnly(f.startDate);
    final end = f.endDate == null ? today : dateOnly(f.endDate!);
    if (end.isBefore(monthStart) || !start.isBefore(monthEnd)) continue;
    var d = start.isBefore(monthStart) ? monthStart : start;
    while (!d.isAfter(end) && d.isBefore(monthEnd)) {
      days.add(d.day);
      d = DateTime(d.year, d.month, d.day + 1);
    }
  }
  return days;
}

/// ¿El ayuno incluye este día? (Un ayuno abierto llega hasta hoy.)
bool fastCoversDay(Fast f, DateTime day) {
  final d = dateOnly(day);
  final start = dateOnly(f.startDate);
  final end = f.endDate == null ? dateOnly(DateTime.now()) : dateOnly(f.endDate!);
  return !d.isBefore(start) && !d.isAfter(end);
}

/// ¿Se puede interrumpir? (En curso o programado, y no interrumpido.)
bool fastCanBeCancelled(Fast f) {
  if (f.cancelledAt != null) return false;
  return fastIsActive(f) || dateOnly(f.startDate).isAfter(dateOnly(DateTime.now()));
}
