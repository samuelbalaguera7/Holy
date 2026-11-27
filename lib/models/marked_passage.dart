import '../data/database/app_database.dart';
import '../utils/formatters.dart';
import 'enums.dart';
import 'marked_verse.dart';

/// Versículos resaltados (o marcados como favoritos) JUNTOS, que se
/// muestran como un solo pasaje: "Juan 3:16-18".
class MarkedPassage {
  MarkedPassage(List<MarkedVerse> verses)
      : items = [...verses]..sort((a, b) => a.verse.id.compareTo(b.verse.id));

  final List<MarkedVerse> items;

  Verse get verse => items.first.verse;
  String get bookName => items.first.bookName;
  DateTime get markedAt => items.first.markedAt;
  HighlightColor? get color => items.first.color;
  List<int> get verseIds => [for (final i in items) i.verse.id];

  /// Identifica el grupo (sirve como clave en las listas).
  String get key => '${verse.id}_${markedAt.microsecondsSinceEpoch}';

  String get reference =>
      '$bookName ${verse.chapter}:${compressVerseNumbers([for (final i in items) i.verse.verse])}';

  /// Texto de todos los versículos; con número si son varios.
  String get content => items.length == 1
      ? verse.content
      : items.map((i) => '${i.verse.verse} ${i.verse.content}').join(' ');
}

/// Agrupa versículos del mismo capítulo, color y momento exacto de marcado.
/// Los marcados uno por uno (en momentos distintos) siguen separados.
/// RENDIMIENTO: una sola pasada sobre la lista, sin consultas extra.
List<MarkedPassage> groupMarkedVerses(List<MarkedVerse> verses) {
  final groups = <String, List<MarkedVerse>>{};
  for (final v in verses) {
    final key = '${v.verse.bookId}_${v.verse.chapter}_${v.color?.name}_'
        '${v.markedAt.microsecondsSinceEpoch}';
    (groups[key] ??= []).add(v);
  }
  return [for (final g in groups.values) MarkedPassage(g)];
}
