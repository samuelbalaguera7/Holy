import 'package:drift/drift.dart';

import '../data/database/app_database.dart';
import '../models/bible_reference.dart';
import '../models/enums.dart';
import '../models/note_card_data.dart';
import '../models/note_detail.dart';
import '../models/note_sort.dart';
import '../models/section_summary.dart';

/// Todo el acceso a datos de secciones y notas pasa por aquí.
///
/// Las pantallas nunca escriben SQL: le piden los datos al repositorio.
/// Así, si mañana cambia una tabla, solo se toca este archivo.
///
/// Los métodos `watch...` devuelven Streams: cuando cambian los datos,
/// Drift vuelve a emitir y la pantalla se actualiza sola (por ejemplo,
/// el contador de notas de un libro al guardar una nota).
class NotesRepository {
  NotesRepository(this._db);

  final AppDatabase _db;

  // ---------------------------------------------------------------------
  // SECCIONES
  // ---------------------------------------------------------------------

  /// Los 66 libros con su número de notas (consulta definida en user.drift).
  Stream<List<SectionSummary>> watchBookSections() =>
      _db.bookSectionsWithNoteCount().watch().map((rows) => [
            for (final r in rows)
              SectionSummary(
                id: r.sectionId,
                name: r.bookName,
                noteCount: r.noteCount,
                bookId: r.bookId,
              ),
          ]);

  /// Secciones creadas por el usuario, ordenadas por nombre.
  Stream<List<SectionSummary>> watchCustomSections() =>
      _db.customSectionsWithNoteCount().watch().map((rows) => [
            for (final r in rows)
              SectionSummary(
                id: r.sectionId,
                name: r.name ?? '',
                noteCount: r.noteCount,
              ),
          ]);

  /// Datos de una sección concreta (libro o personalizada).
  Future<SectionSummary> getSection(int sectionId) async {
    final row = await _db.customSelect(
      'SELECT s.id AS id, COALESCE(s.name, b.name) AS name, '
      's.book_id AS book_id, '
      '(SELECT COUNT(*) FROM notes n WHERE n.section_id = s.id) AS note_count '
      'FROM sections s LEFT JOIN books b ON b.id = s.book_id '
      'WHERE s.id = ?',
      variables: [Variable.withInt(sectionId)],
      readsFrom: {_db.sections, _db.books, _db.notes},
    ).getSingle();

    return SectionSummary(
      id: row.read<int>('id'),
      name: row.read<String>('name'),
      noteCount: row.read<int>('note_count'),
      bookId: row.readNullable<int>('book_id'),
    );
  }

  /// Id de la sección de un libro (la usará la Biblia en la etapa 3 para
  /// crear una nota desde un versículo).
  Future<int> getBookSectionId(int bookId) async {
    final section = await (_db.select(_db.sections)
          ..where((s) => s.bookId.equals(bookId)))
        .getSingle();
    return section.id;
  }

  Future<int> createCustomSection(String name) {
    return _db.into(_db.sections).insert(
          SectionsCompanion.insert(
            type: SectionType.custom,
            name: Value(name.trim()),
            createdAt: DateTime.now(),
          ),
        );
  }

  /// Sección personalizada con ese nombre; la crea si no existe.
  /// La usan las notas recibidas en archivos .holy.
  Future<int> getOrCreateCustomSection(String name) async {
    final clean = name.trim();
    final existing = await (_db.select(_db.sections)
          ..where((s) => s.bookId.isNull() & s.name.equals(clean))
          ..limit(1))
        .getSingleOrNull();
    return existing?.id ?? await createCustomSection(clean);
  }

  /// Solo aplica a secciones personalizadas: el CHECK de la tabla impide
  /// ponerle nombre a una sección de libro.
  Future<void> renameSection(int sectionId, String name) {
    return (_db.update(_db.sections)..where((s) => s.id.equals(sectionId)))
        .write(SectionsCompanion(name: Value(name.trim())));
  }

  /// Borra una sección personalizada y, en cascada, sus notas y referencias.
  /// Las secciones de libros están protegidas por un trigger en la base.
  Future<void> deleteSection(int sectionId) {
    return (_db.delete(_db.sections)..where((s) => s.id.equals(sectionId)))
        .go();
  }

  // ---------------------------------------------------------------------
  // NOTAS
  // ---------------------------------------------------------------------

  /// Notas de una sección en el orden elegido. Usa los índices
  /// (section_id, created_at) y (section_id, updated_at).
  Stream<List<Note>> watchNotes(int sectionId, NoteSort sort) {
    final query = _db.select(_db.notes)
      ..where((n) => n.sectionId.equals(sectionId))
      ..orderBy([
        (n) => switch (sort) {
              NoteSort.newest => OrderingTerm.desc(n.createdAt),
              NoteSort.oldest => OrderingTerm.asc(n.createdAt),
              NoteSort.recentlyEdited => OrderingTerm.desc(n.updatedAt),
              NoteSort.title =>
                OrderingTerm.asc(n.title.collate(Collate.noCase)),
            },
        // Desempate estable: si dos notas tienen la misma fecha.
        (n) => OrderingTerm.desc(n.id),
      ]);
    return query.watch();
  }

  Future<NoteDetail?> getNote(int noteId) async {
    final note = await (_db.select(_db.notes)
          ..where((n) => n.id.equals(noteId)))
        .getSingleOrNull();
    if (note == null) return null;

    final refs = await (_db.select(_db.noteReferences)
          ..where((r) => r.noteId.equals(noteId))
          ..orderBy([(r) => OrderingTerm.asc(r.id)]))
        .get();

    return NoteDetail(
      note: note,
      references: [
        for (final r in refs)
          BibleReference(
            bookId: r.bookId,
            chapter: r.chapter,
            verseStart: r.verseStart,
            verseEnd: r.verseEnd,
          ),
      ],
    );
  }

  /// Crea ([noteId] null) o actualiza una nota junto con sus referencias.
  /// Las fechas se registran aquí, automáticamente. Todo ocurre en una
  /// transacción: o se guarda completo, o no se guarda nada.
  Future<int> saveNote({
    int? noteId,
    required int sectionId,
    required String title,
    required String content,
    required List<BibleReference> references,
    String author = '',
  }) {
    return _db.transaction(() async {
      final now = DateTime.now();
      final int id;

      if (noteId == null) {
        id = await _db.into(_db.notes).insert(
              NotesCompanion.insert(
                sectionId: sectionId,
                title: title,
                author: Value(author.trim()),
                contentMarkdown: Value(content),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        id = noteId;
        await (_db.update(_db.notes)..where((n) => n.id.equals(id))).write(
          NotesCompanion(
            title: Value(title),
            author: Value(author.trim()),
            contentMarkdown: Value(content),
            updatedAt: Value(now),
          ),
        );
        // Las referencias se reemplazan completas: es más simple y seguro
        // que calcular cuáles cambiaron.
        await (_db.delete(_db.noteReferences)
              ..where((r) => r.noteId.equals(id)))
            .go();
      }

      await _db.batch((batch) {
        batch.insertAll(_db.noteReferences, [
          for (final r in references)
            NoteReferencesCompanion.insert(
              noteId: id,
              bookId: r.bookId,
              chapter: Value(r.chapter),
              verseStart: Value(r.verseStart),
              verseEnd: Value(r.verseEnd),
            ),
        ]);
      });
      return id;
    });
  }

  // ---------------------------------------------------------------------
  // NOTAS DESDE LA BIBLIA
  // ---------------------------------------------------------------------

  /// Versículos de un capítulo que tienen al menos una nota (para el
  /// indicador del lector). Los rangos se expanden: Juan 3:16-18 marca
  /// 16, 17 y 18. Usa el índice (book_id, chapter, verse_start).
  Stream<Set<int>> watchAnnotatedVerses(int bookId, int chapter) {
    final query = _db.select(_db.noteReferences)
      ..where((r) =>
          r.bookId.equals(bookId) &
          r.chapter.equals(chapter) &
          r.verseStart.isNotNull());
    return query.watch().map((refs) => {
          for (final r in refs)
            for (var v = r.verseStart!; v <= (r.verseEnd ?? r.verseStart!); v++)
              v,
        });
  }

  /// Notas cuyo versículo o rango incluye este versículo, de cualquier
  /// sección (libro o personalizada), las más recientes primero.
  Stream<List<Note>> watchNotesForVerse(int bookId, int chapter, int verse) {
    final refs = _db.noteReferences;
    final query = _db.select(_db.notes).join([
      innerJoin(refs, refs.noteId.equalsExp(_db.notes.id)),
    ])
      ..where(refs.bookId.equals(bookId) &
          refs.chapter.equals(chapter) &
          refs.verseStart.isSmallerOrEqualValue(verse) &
          coalesce([refs.verseEnd, refs.verseStart])
              .isBiggerOrEqualValue(verse))
      ..orderBy([OrderingTerm.desc(_db.notes.createdAt)]);

    return query.watch().map((rows) {
      // Una nota con dos referencias al mismo versículo saldría repetida.
      final seen = <int>{};
      final notes = <Note>[];
      for (final row in rows) {
        final note = row.readTable(_db.notes);
        if (seen.add(note.id)) notes.add(note);
      }
      return notes;
    });
  }

  // ---------------------------------------------------------------------
  // TARJETAS, BÚSQUEDA, INICIO Y CALENDARIO
  // ---------------------------------------------------------------------

  /// Notas de una sección con sus referencias, para las tarjetas.
  /// RENDIMIENTO: 2 consultas en total (notas + referencias de TODAS esas
  /// notas a la vez), no una consulta por cada tarjeta.
  Stream<List<NoteCardData>> watchNoteCards(int sectionId, NoteSort sort) {
    return watchNotes(sectionId, sort).asyncMap((notes) async {
      if (notes.isEmpty) return const <NoteCardData>[];
      final refs = await (_db.select(_db.noteReferences)
            ..where((r) => r.noteId.isIn(notes.map((n) => n.id)))
            ..orderBy([(r) => OrderingTerm.asc(r.id)]))
          .get();
      final byNote = <int, List<BibleReference>>{};
      for (final r in refs) {
        (byNote[r.noteId] ??= []).add(BibleReference(
          bookId: r.bookId,
          chapter: r.chapter,
          verseStart: r.verseStart,
          verseEnd: r.verseEnd,
        ));
      }
      return [
        for (final n in notes)
          NoteCardData(note: n, references: byNote[n.id] ?? const []),
      ];
    });
  }

  /// Búsqueda en títulos y contenido de todas las notas (máx. 50).
  Future<List<Note>> searchNotes(String query) {
    final text = query.replaceAll(RegExp(r'[%_]'), '');
    final pattern = '%$text%';
    return (_db.select(_db.notes)
          ..where((n) => n.title.like(pattern) | n.contentMarkdown.like(pattern))
          ..orderBy([(n) => OrderingTerm.desc(n.updatedAt)])
          ..limit(50))
        .get();
  }

  /// Última nota editada (para Inicio).
  Stream<Note?> watchLatestNote() {
    return (_db.select(_db.notes)
          ..orderBy([(n) => OrderingTerm.desc(n.updatedAt)])
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Notas creadas en un rango de fechas (para el calendario).
  Stream<List<Note>> watchNotesBetween(DateTime start, DateTime end) {
    return (_db.select(_db.notes)
          ..where((n) =>
              n.createdAt.isBiggerOrEqualValue(start) &
              n.createdAt.isSmallerThanValue(end))
          ..orderBy([(n) => OrderingTerm.asc(n.createdAt)]))
        .watch();
  }

  /// Borra la nota; sus referencias se borran en cascada.
  Future<void> deleteNote(int noteId) {
    return (_db.delete(_db.notes)..where((n) => n.id.equals(noteId))).go();
  }
}
