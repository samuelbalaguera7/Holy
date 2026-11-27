import '../data/database/app_database.dart';
import 'enums.dart';

/// Un versículo resaltado o favorito, listo para mostrar en una lista.
class MarkedVerse {
  const MarkedVerse({
    required this.verse,
    required this.bookName,
    required this.markedAt,
    this.color,
  });

  final Verse verse;
  final String bookName;

  /// Fecha en que se resaltó o se marcó como favorito.
  final DateTime markedAt;

  /// Solo en resaltados.
  final HighlightColor? color;

  String get reference => '$bookName ${verse.chapter}:${verse.verse}';
}
