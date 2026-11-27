import 'package:drift/drift.dart';

import '../data/database/app_database.dart';
import '../services/book_import.dart';

/// Capítulo para el índice (sin el texto, que puede ser largo).
class ChapterSummary {
  const ChapterSummary({
    required this.id,
    required this.position,
    required this.title,
    required this.readAt,
    required this.hasLearned,
  });

  final int id;
  final int position;
  final String title;
  final DateTime? readAt;
  final bool hasLearned;

  bool get isRead => readAt != null;
}

/// Lo aprendido en un capítulo (pantalla "Lo que aprendí" del libro).
class ChapterLearning {
  const ChapterLearning(this.chapterId, this.position, this.title, this.learned);
  final int chapterId;
  final int position;
  final String title;
  final String learned;
}

/// Libros propios (.md): capítulos, lectura y lo aprendido.
///
/// RENDIMIENTO: los índices y listas NUNCA traen el texto de los capítulos
/// (selectOnly con solo las columnas necesarias); el texto se lee solo al
/// abrir un capítulo.
class ReadingRepository {
  ReadingRepository(this._db);

  final AppDatabase _db;

  ReadingChapters get _c => _db.readingChapters;

  Stream<List<ReadingBook>> watchBooks() => (_db.select(_db.readingBooks)
        ..orderBy([(b) => OrderingTerm.desc(b.updatedAt)]))
      .watch();

  Stream<ReadingBook?> watchBook(int id) =>
      (_db.select(_db.readingBooks)..where((b) => b.id.equals(id)))
          .watchSingleOrNull();

  /// (libro, fecha) de todos los capítulos leídos: de aquí salen el avance
  /// y la racha de cada libro. Usa idx_reading_chapters_read.
  Stream<List<(int, DateTime)>> watchReadDates() {
    final q = _db.selectOnly(_c)
      ..addColumns([_c.bookId, _c.readAt])
      ..where(_c.readAt.isNotNull());
    return q.watch().map((rows) => [
          for (final r in rows) (r.read(_c.bookId)!, r.read(_c.readAt)!),
        ]);
  }

  Stream<List<ChapterSummary>> watchChapterIndex(int bookId) {
    final learnedLength = _c.learned.length;
    final q = _db.selectOnly(_c)
      ..addColumns([_c.id, _c.position, _c.title, _c.readAt, learnedLength])
      ..where(_c.bookId.equals(bookId))
      ..orderBy([OrderingTerm.asc(_c.position)]);
    return q.watch().map((rows) => [
          for (final r in rows)
            ChapterSummary(
              id: r.read(_c.id)!,
              position: r.read(_c.position)!,
              title: r.read(_c.title)!,
              readAt: r.read(_c.readAt),
              hasLearned: (r.read(learnedLength) ?? 0) > 0,
            ),
        ]);
  }

  Stream<ReadingChapter?> watchChapter(int id) =>
      (_db.select(_c)..where((c) => c.id.equals(id))).watchSingleOrNull();

  Future<ReadingChapter?> getChapter(int id) =>
      (_db.select(_c)..where((c) => c.id.equals(id))).getSingleOrNull();

  /// Capítulos con algo aprendido, en orden.
  Stream<List<ChapterLearning>> watchLearnings(int bookId) {
    final q = _db.selectOnly(_c)
      ..addColumns([_c.id, _c.position, _c.title, _c.learned])
      ..where(_c.bookId.equals(bookId) & _c.learned.equals('').not())
      ..orderBy([OrderingTerm.asc(_c.position)]);
    return q.watch().map((rows) => [
          for (final r in rows)
            ChapterLearning(r.read(_c.id)!, r.read(_c.position)!,
                r.read(_c.title)!, r.read(_c.learned)!),
        ]);
  }

  /// Guarda un libro ya separado en capítulos. Devuelve su id.
  Future<int> importBook(ImportedBook book, {required String title}) {
    return _db.transaction(() async {
      final now = DateTime.now();
      final id = await _db.into(_db.readingBooks).insert(
            ReadingBooksCompanion.insert(
              title: title.trim().isEmpty ? book.title : title.trim(),
              author: Value(book.author),
              chapterCount: book.chapters.length,
              createdAt: now,
              updatedAt: now,
            ),
          );
      await _db.batch((batch) {
        batch.insertAll(_c, [
          for (var i = 0; i < book.chapters.length; i++)
            ReadingChaptersCompanion.insert(
              bookId: id,
              position: i,
              title: book.chapters[i].title,
              content: book.chapters[i].content,
            ),
        ]);
      });
      return id;
    });
  }

  /// Último capítulo abierto (y el libro sube al principio de la lista).
  Future<void> setLastChapter(int bookId, int position) =>
      (_db.update(_db.readingBooks)..where((b) => b.id.equals(bookId))).write(
        ReadingBooksCompanion(
          lastChapter: Value(position),
          updatedAt: Value(DateTime.now()),
        ),
      );

  /// Marca o desmarca un capítulo como leído ([readAt] null = sin leer).
  Future<void> setRead(int chapterId, DateTime? readAt) =>
      (_db.update(_c)..where((c) => c.id.equals(chapterId)))
          .write(ReadingChaptersCompanion(readAt: Value(readAt)));

  Future<void> saveLearned(int chapterId, String text) =>
      (_db.update(_c)..where((c) => c.id.equals(chapterId))).write(
        ReadingChaptersCompanion(
          learned: Value(text.trimRight()),
          learnedAt: Value(text.trim().isEmpty ? null : DateTime.now()),
        ),
      );

  Future<void> rename(int bookId, String title) =>
      (_db.update(_db.readingBooks)..where((b) => b.id.equals(bookId)))
          .write(ReadingBooksCompanion(title: Value(title.trim())));

  /// Borra el libro y, en cascada, sus capítulos.
  Future<void> delete(int bookId) =>
      (_db.delete(_db.readingBooks)..where((b) => b.id.equals(bookId))).go();
}
