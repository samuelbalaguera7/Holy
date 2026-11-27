import 'package:drift/drift.dart';

import '../data/database/app_database.dart';
import '../models/enums.dart';
import '../models/marked_verse.dart';
import '../models/verse_id.dart';

/// Resaltados y favoritos: las dos formas de "marcar" un versículo.
///
/// Ambas tablas usan verse_id como clave primaria (un versículo tiene como
/// máximo un resaltado y es favorito o no lo es), así que las búsquedas
/// por versículo o por capítulo van directo a la clave, sin índices extra.
class VerseMarksRepository {
  VerseMarksRepository(this._db);

  final AppDatabase _db;

  // ---------------------------------------------------------------------
  // RESALTADOS
  // ---------------------------------------------------------------------

  /// Resaltados de un capítulo: {número de versículo: color}.
  /// Como el id es LLCCCVVV, el capítulo completo es un rango contiguo
  /// de la clave primaria: Juan 3 = 43003001..43003999.
  Stream<Map<int, HighlightColor>> watchChapterHighlights(
      int bookId, int chapter) {
    final query = _db.select(_db.highlights)
      ..where((h) => h.verseId.isBetweenValues(
            VerseId.encode(bookId, chapter, 1),
            VerseId.encode(bookId, chapter, 999),
          ));
    return query.watch().map((rows) => {
          for (final h in rows) VerseId.verseOf(h.verseId): h.color,
        });
  }

  Stream<HighlightColor?> watchHighlight(int verseId) {
    return (_db.select(_db.highlights)
          ..where((h) => h.verseId.equals(verseId)))
        .watchSingleOrNull()
        .map((h) => h?.color);
  }

  /// Resalta o cambia el color (inserta o actualiza en una sola operación).
  Future<void> setHighlight(int verseId, HighlightColor color) {
    return _db.into(_db.highlights).insertOnConflictUpdate(
          HighlightsCompanion.insert(
            verseId: Value(verseId),
            color: color,
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<void> removeHighlight(int verseId) {
    return (_db.delete(_db.highlights)
          ..where((h) => h.verseId.equals(verseId)))
        .go();
  }

  /// Todos los resaltados, los más recientes primero.
  /// [color] null = todos los colores. Usa el índice (color, created_at).
  Stream<List<MarkedVerse>> watchHighlights({HighlightColor? color}) {
    final h = _db.highlights;
    final v = _db.verses;
    final b = _db.books;
    final query = _db.select(h).join([
      innerJoin(v, v.id.equalsExp(h.verseId)),
      innerJoin(b, b.id.equalsExp(v.bookId)),
    ]);
    if (color != null) {
      // ENUMNAME guarda el nombre del enum como texto ('yellow').
      query.where(h.color.equals(color.name));
    }
    query.orderBy([OrderingTerm.desc(h.createdAt)]);

    return query.watch().map((rows) => [
          for (final row in rows)
            MarkedVerse(
              verse: row.readTable(v),
              bookName: row.readTable(b).name,
              markedAt: row.readTable(h).createdAt,
              color: row.readTable(h).color,
            ),
        ]);
  }

  // ---------------------------------------------------------------------
  // FAVORITOS
  // ---------------------------------------------------------------------

  Stream<bool> watchIsFavorite(int verseId) {
    return (_db.select(_db.favorites)
          ..where((f) => f.verseId.equals(verseId)))
        .watchSingleOrNull()
        .map((f) => f != null);
  }

  /// [at] permite restaurar la fecha original al deshacer un borrado.
  Future<void> addFavorite(int verseId, {DateTime? at}) {
    return _db.into(_db.favorites).insertOnConflictUpdate(
          FavoritesCompanion.insert(
            verseId: Value(verseId),
            createdAt: at ?? DateTime.now(),
          ),
        );
  }

  Future<void> removeFavorite(int verseId) {
    return (_db.delete(_db.favorites)..where((f) => f.verseId.equals(verseId)))
        .go();
  }

  Future<void> toggleFavorite(int verseId, {required bool isFavorite}) =>
      isFavorite ? removeFavorite(verseId) : addFavorite(verseId);

  /// Favoritos ordenados por fecha en que se agregaron (recientes primero).
  Stream<List<MarkedVerse>> watchFavorites() {
    final f = _db.favorites;
    final v = _db.verses;
    final b = _db.books;
    final query = _db.select(f).join([
      innerJoin(v, v.id.equalsExp(f.verseId)),
      innerJoin(b, b.id.equalsExp(v.bookId)),
    ])
      ..orderBy([OrderingTerm.desc(f.createdAt)]);

    return query.watch().map((rows) => [
          for (final row in rows)
            MarkedVerse(
              verse: row.readTable(v),
              bookName: row.readTable(b).name,
              markedAt: row.readTable(f).createdAt,
            ),
        ]);
  }

  // ---------------------------------------------------------------------
  // VARIOS VERSÍCULOS A LA VEZ
  // ---------------------------------------------------------------------

  /// Resalta varios versículos con la MISMA fecha exacta: así se reconocen
  /// como un solo pasaje en la lista de resaltados.
  /// RENDIMIENTO: una sola escritura en lote, no una por versículo.
  Future<void> setHighlights(Iterable<int> verseIds, HighlightColor color) {
    final now = DateTime.now();
    return _db.batch((batch) {
      batch.insertAllOnConflictUpdate(_db.highlights, [
        for (final id in verseIds)
          HighlightsCompanion.insert(verseId: Value(id), color: color, createdAt: now),
      ]);
    });
  }

  Future<void> removeHighlights(Iterable<int> verseIds) {
    return (_db.delete(_db.highlights)
          ..where((h) => h.verseId.isIn(verseIds)))
        .go();
  }

  Future<void> addFavorites(Iterable<int> verseIds, {DateTime? at}) {
    final when = at ?? DateTime.now();
    return _db.batch((batch) {
      batch.insertAllOnConflictUpdate(_db.favorites, [
        for (final id in verseIds)
          FavoritesCompanion.insert(verseId: Value(id), createdAt: when),
      ]);
    });
  }

  Future<void> removeFavorites(Iterable<int> verseIds) {
    return (_db.delete(_db.favorites)..where((f) => f.verseId.isIn(verseIds)))
        .go();
  }
}
