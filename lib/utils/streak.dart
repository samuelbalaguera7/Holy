import 'formatters.dart';

/// Racha de lectura a partir de las fechas en que se leyó algo.
class Streak {
  const Streak({required this.current, required this.best, required this.readToday});

  static const none = Streak(current: 0, best: 0, readToday: false);

  /// Días seguidos hasta hoy. Si hoy aún no se ha leído pero ayer sí, la
  /// racha sigue viva (se pierde solo si pasa un día entero sin leer).
  final int current;

  /// La racha más larga.
  final int best;
  final bool readToday;

  /// Varias lecturas el mismo día cuentan como un solo día.
  factory Streak.fromDates(Iterable<DateTime> dates, {DateTime? now}) {
    final days = {for (final d in dates) dateOnly(d)}.toList()..sort();
    if (days.isEmpty) return none;

    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      run = _isNextDay(days[i - 1], days[i]) ? run + 1 : 1;
      if (run > best) best = run;
    }

    final today = dateOnly(now ?? DateTime.now());
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final last = days.last;
    final readToday = last == today;
    var current = 0;
    if (readToday || last == yesterday) {
      current = 1;
      for (var i = days.length - 1; i > 0; i--) {
        if (!_isNextDay(days[i - 1], days[i])) break;
        current++;
      }
    }
    return Streak(current: current, best: best, readToday: readToday);
  }

  /// ¿[b] es el día siguiente de [a]? (por calendario, no por horas).
  static bool _isNextDay(DateTime a, DateTime b) =>
      DateTime(a.year, a.month, a.day + 1) == b;
}

/// "1 día", "5 días"
String streakLabel(int days) => days == 1 ? '1 día' : '$days días';
