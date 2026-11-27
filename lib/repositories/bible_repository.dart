import 'package:drift/drift.dart';

import '../data/database/app_database.dart';
import '../utils/text_normalizer.dart';

/// Acceso al contenido fijo: libros, versículos y diccionario.
class BibleRepository {
  BibleRepository(this._db);

  final AppDatabase _db;

  /// Los 66 libros en orden canónico.
  Future<List<Book>> getBooks() {
    return (_db.select(_db.books)..orderBy([(b) => OrderingTerm.asc(b.id)]))
        .get();
  }

  /// Un capítulo completo. Solo se carga el capítulo que se está leyendo
  /// (carga perezosa); usa el índice (book_id, chapter, verse).
  Future<List<Verse>> getChapter(int bookId, int chapter) {
    return (_db.select(_db.verses)
          ..where((v) => v.bookId.equals(bookId) & v.chapter.equals(chapter))
          ..orderBy([(v) => OrderingTerm.asc(v.verse)]))
        .get();
  }

  /// Número de versículos de un capítulo (null si no hay datos).
  Future<int?> verseCount(int bookId, int chapter) {
    final maxVerse = _db.verses.verse.max();
    final query = _db.selectOnly(_db.verses)
      ..addColumns([maxVerse])
      ..where(_db.verses.bookId.equals(bookId) &
          _db.verses.chapter.equals(chapter));
    return query.map((row) => row.read(maxVerse)).getSingle();
  }

  /// Palabras del diccionario vinculadas a un versículo.
  /// Usa el índice idx_dictionary_links_verse.
  Future<List<DictionaryEntry>> dictionaryForVerse(int verseId) {
    final entries = _db.dictionaryEntries;
    final links = _db.dictionaryVerseLinks;
    final query = _db.select(entries).join([
      innerJoin(links, links.entryId.equalsExp(entries.id)),
    ])
      ..where(links.verseId.equals(verseId))
      ..orderBy([OrderingTerm.asc(entries.spanishWordSearch)]);
    return query.map((row) => row.readTable(entries)).get();
  }

  /// Busca en el diccionario:
  ///   "H430" / "g25"  -> número de Strong exacto
  ///   "430"           -> H430 y G430
  ///   "espiritu"      -> palabras que empiezan así (sin importar tildes)
  /// Sin texto devuelve las primeras palabras en orden alfabético.
  Future<List<DictionaryEntry>> searchDictionary(String rawQuery) {
    final e = _db.dictionaryEntries;
    final query = rawQuery.trim();
    final strong = RegExp(r'^([HhGg])?(\d+)$').firstMatch(query);

    final select = _db.select(e)
      ..orderBy([(t) => OrderingTerm.asc(t.spanishWordSearch)])
      ..limit(50);

    if (strong != null) {
      final number = strong.group(2)!;
      final prefix = strong.group(1)?.toUpperCase();
      select.where((t) => prefix != null
          ? t.strongNumber.equals('$prefix$number')
          : t.strongNumber.isIn(['H$number', 'G$number']));
    } else if (query.isNotEmpty) {
      // Se quitan % y _ para que no actúen como comodines de LIKE.
      final text = normalizeForSearch(query).replaceAll(RegExp(r'[%_]'), '');
      // Patrón "texto%" (sin comodín inicial): SQLite usa el índice.
      select.where((t) => t.spanishWordSearch.like('$text%'));
    }
    return select.get();
  }

  /// Versículos donde aparece una palabra, en orden bíblico (máx. 200).
  Future<List<({Verse verse, String bookName})>> versesForEntry(int entryId) {
    final l = _db.dictionaryVerseLinks;
    final v = _db.verses;
    final b = _db.books;
    final query = _db.select(l).join([
      innerJoin(v, v.id.equalsExp(l.verseId)),
      innerJoin(b, b.id.equalsExp(v.bookId)),
    ])
      ..where(l.entryId.equals(entryId))
      ..orderBy([OrderingTerm.asc(v.id)])
      ..limit(200);
    return query
        .map((row) => (verse: row.readTable(v), bookName: row.readTable(b).name))
        .get();
  }
}
