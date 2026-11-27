import 'dart:convert';

import 'package:drift/drift.dart';

import '../../data/database/app_database.dart';
import '../../models/enums.dart';

/// Error de formato al leer un respaldo (mensaje listo para mostrar).
class BackupFormatException implements Exception {
  BackupFormatException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Respaldo ya leído y validado, listo para mostrar su resumen y restaurar.
class BackupFile {
  BackupFile({required this.exportedAt, required this.tables});

  final DateTime exportedAt;
  final Map<String, List<Map<String, dynamic>>> tables;

  int count(String table) => tables[table]?.length ?? 0;
}

/// Convierte los datos del usuario a JSON y los restaura.
///
/// Solo incluye las tablas de AppDatabase.userTables: la Biblia y el
/// diccionario nunca entran al respaldo porque ya vienen con la app.
/// No sabe DÓNDE se guarda el archivo; eso es tarea de BackupDestination.
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const _appId = 'devocionales';
  static const _format = 1;

  /// "devocionales_respaldo_2026-10-01.json"
  String fileName([DateTime? date]) {
    final d = date ?? DateTime.now();
    final day = '${d.year}-${_two(d.month)}-${_two(d.day)}';
    return 'devocionales_respaldo_$day.json';
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  // ---------------------------------------------------------------------
  // EXPORTAR
  // ---------------------------------------------------------------------

  Future<String> exportJson() async {
    final tables = <String, List<Map<String, dynamic>>>{};
    for (final table in _db.userTables) {
      final rows = await _db.customSelect(
        'SELECT * FROM ${table.actualTableName}',
        readsFrom: {table},
      ).get();
      tables[table.actualTableName] = [
        for (final row in rows) row.data,
      ];
    }
    return jsonEncode({
      'app': _appId,
      'format': _format,
      'schemaVersion': _db.schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'tables': tables,
    });
  }

  // ---------------------------------------------------------------------
  // LEER Y VALIDAR
  // ---------------------------------------------------------------------

  BackupFile parse(String content) {
    final Object? json;
    try {
      json = jsonDecode(content);
    } on FormatException {
      throw BackupFormatException('El archivo no es un respaldo válido.');
    }
    if (json is! Map<String, dynamic> || json['app'] != _appId) {
      throw BackupFormatException('El archivo no es un respaldo de esta app.');
    }
    final schema = json['schemaVersion'];
    if (schema is! int || schema > _db.schemaVersion) {
      throw BackupFormatException(
          'Este respaldo se creó con una versión más nueva de la app. '
          'Actualiza la app e inténtalo de nuevo.');
    }
    // Cuando cambie el esquema (schemaVersion 2, 3...), aquí se convertirán
    // los respaldos antiguos al formato nuevo antes de restaurarlos.

    final rawTables = json['tables'];
    if (rawTables is! Map<String, dynamic>) {
      throw BackupFormatException('El respaldo está incompleto.');
    }
    return BackupFile(
      exportedAt: DateTime.tryParse('${json['exportedAt']}') ?? DateTime.now(),
      tables: {
        for (final entry in rawTables.entries)
          entry.key: [
            for (final row in entry.value as List)
              (row as Map).cast<String, dynamic>(),
          ],
      },
    );
  }

  // ---------------------------------------------------------------------
  // RESTAURAR
  // ---------------------------------------------------------------------

  /// Reemplaza TODOS los datos del usuario por los del respaldo, en una
  /// sola transacción: si algo falla, los datos actuales quedan intactos.
  Future<void> restore(BackupFile backup) {
    List<Map<String, dynamic>> rows(String table) =>
        backup.tables[table] ?? const [];

    return _db.transaction(() async {
      // 1. Borrar datos actuales (hijos antes que padres). Las 66 secciones
      //    de libros se conservan: el trigger impide borrarlas.
      for (final name in const [
        'note_references',
        'notes',
        'prayer_references',
        'prayer_requests',
        'highlights',
        'favorites',
        'fasts',
        'commitments',
        'learnings',
        'reading_chapters',
        'reading_books',
      ]) {
        await _db.customStatement('DELETE FROM $name');
      }
      await (_db.delete(_db.sections)..where((s) => s.bookId.isNull())).go();

      // 2. Secciones. Los ids pueden diferir entre teléfonos, así que se
      //    arma un mapa id del respaldo -> id en este teléfono.
      final bookSections = {
        for (final s in await (_db.select(_db.sections)
              ..where((s) => s.bookId.isNotNull()))
            .get())
          s.bookId!: s.id,
      };
      final sectionIds = <int, int>{};
      for (final json in rows('sections')) {
        final section = Section.fromJson(json);
        final bookId = section.bookId;
        if (bookId != null) {
          final current = bookSections[bookId];
          if (current != null) sectionIds[section.id] = current;
        } else {
          sectionIds[section.id] = await _db.into(_db.sections).insert(
                SectionsCompanion.insert(
                  type: SectionType.custom,
                  name: Value(section.name),
                  createdAt: section.createdAt,
                ),
              );
        }
      }

      // 3. Notas con su sección traducida; referencias solo de notas válidas.
      final notes = [
        // Respaldos anteriores a la v12 no traen el autor: queda vacío.
        for (final json in [
          for (final j in rows('notes')) {'author': '', ...j},
        ])
          if (sectionIds[Note.fromJson(json).sectionId] case final sectionId?)
            Note.fromJson(json).copyWith(sectionId: sectionId),
      ];
      final noteIds = {for (final n in notes) n.id};
      final prayers = [for (final j in rows('prayer_requests')) PrayerRequest.fromJson(j)];
      final prayerIds = {for (final p in prayers) p.id};

      // 4. Todo lo demás conserva sus ids (las tablas quedaron vacías).
      //    Resaltados y favoritos usan el id estable del versículo.
      await _db.batch((batch) {
        batch.insertAll(_db.notes, notes);
        batch.insertAll(_db.noteReferences, [
          for (final j in rows('note_references'))
            if (noteIds.contains(NoteReference.fromJson(j).noteId))
              NoteReference.fromJson(j),
        ]);
        batch.insertAll(_db.prayerRequests, prayers);
        batch.insertAll(_db.prayerReferences, [
          for (final j in rows('prayer_references'))
            if (prayerIds.contains(PrayerReference.fromJson(j).prayerId))
              PrayerReference.fromJson(j),
        ]);
        batch.insertAll(_db.highlights,
            [for (final j in rows('highlights')) Highlight.fromJson(j)]);
        // Los respaldos anteriores a los ayunos simplemente no traen esta tabla.
        batch.insertAll(_db.fasts,
            [for (final j in rows('fasts')) Fast.fromJson(j)]);
        batch.insertAll(_db.commitments,
            [for (final j in rows('commitments')) Commitment.fromJson(j)]);
        batch.insertAll(_db.learnings,
            [for (final j in rows('learnings')) Learning.fromJson(j)]);
        // Libros antes que sus capítulos (clave foránea).
        batch.insertAll(_db.readingBooks,
            [for (final j in rows('reading_books')) ReadingBook.fromJson(j)]);
        batch.insertAll(_db.readingChapters, [
          for (final j in rows('reading_chapters')) ReadingChapter.fromJson(j)
        ]);
        batch.insertAll(_db.favorites,
            [for (final j in rows('favorites')) Favorite.fromJson(j)]);
      });
    });
  }
}
