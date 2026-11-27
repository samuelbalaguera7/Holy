import 'package:flutter/foundation.dart';

/// Referencia bíblica independiente de la base de datos.
///
/// La usan tanto las notas como las peticiones de oración. Admite:
///   - Libro completo:        Juan            (chapter = null)
///   - Capítulo completo:     Juan 3          (verseStart = null)
///   - Un versículo:          Juan 3:16       (verseEnd = null)
///   - Rango en un capítulo:  Juan 3:16-18
@immutable
class BibleReference {
  BibleReference({
    required this.bookId,
    this.chapter,
    this.verseStart,
    this.verseEnd,
  }) : assert(bookId >= 1 && bookId <= 66),
       assert(_isValid(chapter, verseStart, verseEnd));

  final int bookId;
  final int? chapter;
  final int? verseStart;
  final int? verseEnd;

  /// Mismas reglas que los CHECK de la tabla note_references.
  static bool _isValid(int? chapter, int? start, int? end) {
    if (start != null && chapter == null) return false;
    if (end != null && (start == null || end < start)) return false;
    return true;
  }

  bool get isWholeBook => chapter == null;
  bool get isWholeChapter => chapter != null && verseStart == null;

  /// Último versículo cubierto (igual al inicial si no hay rango).
  int? get lastVerse => verseEnd ?? verseStart;

  /// ¿Esta referencia incluye el versículo indicado?
  /// Solo cuenta referencias con versículo explícito; una referencia a un
  /// capítulo completo no marca cada uno de sus versículos.
  bool includesVerse(int chapter, int verse) {
    final start = verseStart;
    final end = lastVerse;
    if (this.chapter != chapter || start == null || end == null) return false;
    return verse >= start && verse <= end;
  }

  /// Texto legible. El nombre del libro viene de la tabla `books`.
  /// Ejemplo: format('Juan') -> "Juan 3:16-18"
  String format(String bookName) {
    final buffer = StringBuffer(bookName);
    if (chapter != null) buffer.write(' $chapter');
    if (verseStart != null) buffer.write(':$verseStart');
    if (verseEnd != null && verseEnd != verseStart) buffer.write('-$verseEnd');
    return buffer.toString();
  }

  @override
  bool operator ==(Object other) =>
      other is BibleReference &&
      other.bookId == bookId &&
      other.chapter == chapter &&
      other.verseStart == verseStart &&
      other.verseEnd == verseEnd;

  @override
  int get hashCode => Object.hash(bookId, chapter, verseStart, verseEnd);

  @override
  String toString() =>
      'BibleReference($bookId, $chapter, $verseStart, $verseEnd)';
}
