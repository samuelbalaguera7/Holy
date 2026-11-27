import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/database/app_database.dart';
import '../models/enums.dart';
import '../models/verse_id.dart';
import '../utils/text_normalizer.dart';

/// Copia el contenido fijo (libros, versículos, diccionario) desde
/// assets/data/ a SQLite.
///
/// Solo trabaja cuando hace falta: en el primer arranque o cuando una nueva
/// versión de la app trae contenido actualizado. En los demás arranques
/// apenas hace un par de consultas rápidas.
///
/// FORMATOS ESPERADOS
///
/// assets/data/books.json
///   [ {"id": 1, "name": "Génesis", "abbreviation": "Gn",
///      "testament": "oldTestament", "chapter_count": 50}, ... ]
///
/// assets/data/bible.json  (una fila por versículo, formato compacto)
///   { "verses": [ [libro, capítulo, versículo, "texto"], ... ] }
///
/// assets/data/dictionary.json  (opcional hasta la etapa 6)
///   { "entries": [ {"id": 1, "spanish_word": "...", "original_word": "...",
///      "language": "hebrew|aramaic|greek", "transliteration": "...",
///      "pronunciation": "...", "strong_number": "H430",
///      "meaning": "...", "definition": "...",
///      "verses": [1001001, ...] }, ... ] }
class ContentImportService {
  ContentImportService(this._db, {AssetBundle? bundle})
      : _bundle = bundle ?? rootBundle;

  final AppDatabase _db;
  final AssetBundle _bundle;

  /// Súbelos en 1 cada vez que reemplaces el archivo correspondiente en
  /// assets/data/. La app volverá a importar ese contenido al actualizarse.
  ///
  /// Historial de la Biblia:
  ///   1 = muestra de 3 versículos
  ///   2 = Reina-Valera 1909 completa (tools/convert_rv1909.py)
  ///   3 = títulos de los Salmos separados del versículo 1
  static const bibleContentVersion = 3;
  ///
  /// Historial del diccionario:
  ///   1 = muestra de 2 palabras
  ///   2 = 114 palabras clave (tools/build_dictionary.py)
  ///   3 = 184 palabras clave
  ///   4 = 254 palabras clave
  static const dictionaryContentVersion = 4;

  /// 1 = Comentario de Matthew Henry (tools/build_commentary.py)
  static const commentaryContentVersion = 1;

  static const _bibleVersionKey = 'content_version_bible';
  static const _commentaryVersionKey = 'content_version_commentary';
  static const _dictionaryVersionKey = 'content_version_dictionary';

  Future<void> importIfNeeded() async {
    if (await _db.getMeta(_bibleVersionKey) != '$bibleContentVersion') {
      await _importBible();
    }
    if (await _db.getMeta(_dictionaryVersionKey) !=
        '$dictionaryContentVersion') {
      await _importDictionary();
    }
    if (await _db.getMeta(_commentaryVersionKey) !=
        '$commentaryContentVersion') {
      await _importCommentary();
    }
    // Garantiza que exista una sección de notas por cada libro.
    await _ensureBookSections();
  }

  // ---------------------------------------------------------------------

  Future<void> _importBible() async {
    final books = await _decodeAsset('assets/data/books.json') as List<dynamic>;
    final bible =
        await _decodeAsset('assets/data/bible.json') as Map<String, dynamic>;
    final verses = bible['verses'] as List<dynamic>;

    // Todo en una transacción: si algo falla, no queda media Biblia.
    await _db.transaction(() async {
      await _db.batch((batch) {
        // "Upsert" (insertar o actualizar) en vez de borrar y reinsertar:
        // como los ids son estables, los resaltados y favoritos del usuario
        // siguen apuntando al versículo correcto tras una actualización.
        batch.insertAllOnConflictUpdate(_db.books, [
          for (final b in books.cast<Map<String, dynamic>>())
            BooksCompanion.insert(
              id: Value(b['id'] as int),
              name: b['name'] as String,
              abbreviation: b['abbreviation'] as String,
              testament: Testament.values.byName(b['testament'] as String),
              chapterCount: b['chapter_count'] as int,
            ),
        ]);

        batch.insertAllOnConflictUpdate(_db.verses, [
          for (final row in verses.cast<List<dynamic>>())
            VersesCompanion.insert(
              id: Value(VerseId.encode(
                  row[0] as int, row[1] as int, row[2] as int)),
              bookId: row[0] as int,
              chapter: row[1] as int,
              verse: row[2] as int,
              content: row[3] as String,
            ),
        ]);
      });
      await _db.setMeta(_bibleVersionKey, '$bibleContentVersion');
    });
  }

  Future<void> _importDictionary() async {
    final Object? json;
    try {
      json = await _decodeAsset('assets/data/dictionary.json');
    } on FlutterError {
      // El diccionario llega en la etapa 6; mientras tanto no es un error.
      debugPrint('Diccionario no incluido todavía; se omite la importación.');
      return;
    }
    final entries = (json as Map<String, dynamic>)['entries'] as List<dynamic>;

    await _db.transaction(() async {
      await _db.batch((batch) {
        // Ningún dato del usuario apunta al diccionario, así que se puede
        // reemplazar completo sin riesgo.
        batch.deleteAll(_db.dictionaryVerseLinks);
        batch.deleteAll(_db.dictionaryEntries);

        for (final e in entries.cast<Map<String, dynamic>>()) {
          final id = e['id'] as int;
          final word = e['spanish_word'] as String;
          batch.insert(
            _db.dictionaryEntries,
            DictionaryEntriesCompanion.insert(
              id: Value(id),
              spanishWord: word,
              spanishWordSearch: normalizeForSearch(word),
              originalWord: e['original_word'] as String,
              language:
                  OriginalLanguage.values.byName(e['language'] as String),
              transliteration: Value(e['transliteration'] as String?),
              pronunciation: Value(e['pronunciation'] as String?),
              strongNumber:
                  Value((e['strong_number'] as String?)?.toUpperCase()),
              meaning: e['meaning'] as String,
              definition: Value(e['definition'] as String?),
            ),
          );
          final verseIds = (e['verses'] as List<dynamic>? ?? const []).cast<int>();
          for (final verseId in verseIds) {
            batch.insert(
              _db.dictionaryVerseLinks,
              DictionaryVerseLinksCompanion.insert(
                  entryId: id, verseId: verseId),
            );
          }
        }
      });
      await _db.setMeta(_dictionaryVersionKey, '$dictionaryContentVersion');
    });
  }

  Future<void> _importCommentary() async {
    final Object? json;
    try {
      json = await _decodeAsset('assets/data/commentary.json');
    } on FlutterError {
      debugPrint('Comentario no incluido; se omite la importación.');
      return;
    }
    final data = json as Map<String, dynamic>;
    final intros = (data['intros'] as List).cast<List<dynamic>>();
    final chapters = (data['chapters'] as List).cast<List<dynamic>>();
    final sections = (data['sections'] as List).cast<List<dynamic>>();

    // Ningún dato del usuario apunta al comentario: se reemplaza completo.
    await _db.transaction(() async {
      await _db.batch((batch) {
        batch.deleteAll(_db.commentarySections);
        batch.deleteAll(_db.commentaryChapters);
        batch.deleteAll(_db.commentaryBookIntros);
        batch.insertAll(_db.commentaryBookIntros, [
          for (final r in intros)
            CommentaryBookIntrosCompanion.insert(
              bookId: Value(r[0] as int),
              content: r[1] as String,
            ),
        ]);
        batch.insertAll(_db.commentaryChapters, [
          for (final r in chapters)
            CommentaryChaptersCompanion.insert(
              bookId: r[0] as int,
              chapter: r[1] as int,
              outline: r[2] as String,
            ),
        ]);
        batch.insertAll(_db.commentarySections, [
          for (final r in sections)
            CommentarySectionsCompanion.insert(
              bookId: r[0] as int,
              chapter: r[1] as int,
              verseStart: r[2] as int,
              verseEnd: r[3] as int,
              content: r[4] as String,
            ),
        ]);
      });
      await _db.setMeta(_commentaryVersionKey, '$commentaryContentVersion');
    });
  }

  /// Crea las secciones de libros que falten. Es idempotente: se puede
  /// ejecutar en cada arranque sin duplicar nada.
  Future<void> _ensureBookSections() async {
    await _db.customInsert(
      "INSERT INTO sections (type, name, book_id, created_at) "
      "SELECT 'book', NULL, b.id, ? FROM books b "
      'WHERE NOT EXISTS (SELECT 1 FROM sections s WHERE s.book_id = b.id)',
      variables: [Variable<DateTime>(DateTime.now())],
      updates: {_db.sections},
    );
  }

  /// Lee un JSON de assets y lo decodifica en otro isolate: la Biblia
  /// completa pesa varios MB y decodificarla en el hilo principal
  /// congelaría la pantalla de carga.
  Future<Object?> _decodeAsset(String path) async {
    final raw = await _bundle.loadString(path);
    return compute(_decodeJson, raw);
  }
}

/// Función de nivel superior: compute() la ejecuta en otro hilo en Android
/// (la interfaz no se congela) y directamente en la web.
Object? _decodeJson(String raw) => jsonDecode(raw);
