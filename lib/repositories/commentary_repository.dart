import 'package:drift/drift.dart';

import '../data/database/app_database.dart';

/// Comentario bíblico de Matthew Henry (solo lectura).
class CommentaryRepository {
  CommentaryRepository(this._db);

  final AppDatabase _db;

  /// Secciones cuyo rango incluye el versículo (normalmente una).
  /// Usa el índice idx_commentary_location.
  Future<List<CommentarySection>> sectionsForVerse(
      int bookId, int chapter, int verse) {
    return (_db.select(_db.commentarySections)
          ..where((s) =>
              s.bookId.equals(bookId) &
              s.chapter.equals(chapter) &
              s.verseStart.isSmallerOrEqualValue(verse) &
              s.verseEnd.isBiggerOrEqualValue(verse))
          ..orderBy([(s) => OrderingTerm.asc(s.verseStart)]))
        .get();
  }

  /// Todas las secciones de un capítulo, en orden.
  Future<List<CommentarySection>> chapterSections(int bookId, int chapter) {
    return (_db.select(_db.commentarySections)
          ..where((s) => s.bookId.equals(bookId) & s.chapter.equals(chapter))
          ..orderBy([
            (s) => OrderingTerm.asc(s.verseStart),
            (s) => OrderingTerm.asc(s.id),
          ]))
        .get();
  }

  Future<String?> chapterOutline(int bookId, int chapter) async {
    final row = await (_db.select(_db.commentaryChapters)
          ..where((c) => c.bookId.equals(bookId) & c.chapter.equals(chapter)))
        .getSingleOrNull();
    return row?.outline;
  }

  Future<String?> bookIntro(int bookId) async {
    final row = await (_db.select(_db.commentaryBookIntros)
          ..where((i) => i.bookId.equals(bookId)))
        .getSingleOrNull();
    return row?.content;
  }

  /// {versículo inicial: id de sección} de un capítulo, para el indicador
  /// del lector. RENDIMIENTO: no carga el texto de los comentarios.
  Future<Map<int, int>> sectionStarts(int bookId, int chapter) async {
    final s = _db.commentarySections;
    final rows = await (_db.selectOnly(s)
          ..addColumns([s.id, s.verseStart])
          ..where(s.bookId.equals(bookId) & s.chapter.equals(chapter)))
        .get();
    final starts = <int, int>{};
    for (final row in rows) {
      starts.putIfAbsent(row.read(s.verseStart)!, () => row.read(s.id)!);
    }
    return starts;
  }
}
