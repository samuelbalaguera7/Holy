import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

// Los enums los usa el código generado (app_database.g.dart), aunque
// en este archivo no se mencionen directamente.
import '../../models/enums.dart';

// Archivo generado por build_runner. No lo edites a mano.
part 'app_database.g.dart';

/// Punto de acceso único a la base de datos SQLite de la app.
///
/// Las tablas NO se declaran aquí: están escritas en SQL en los archivos
/// .drift de la carpeta tables/. Drift lee ese SQL y genera las clases
/// Dart (Book, Verse, Note, NotesCompanion, etc.) en app_database.g.dart.
@DriftDatabase(include: {
  'tables/content.drift', // Contenido fijo: Biblia, diccionario, metadatos
  'tables/user.drift',    // Datos del usuario: lo que va al respaldo
})
class AppDatabase extends _$AppDatabase {
  /// Sin argumentos abre el archivo real del teléfono. `driftDatabase`
  /// ejecuta SQLite en un isolate (hilo) aparte, así las consultas pesadas
  /// nunca congelan la interfaz.
  ///
  /// [executor] permite usar una base en memoria en las pruebas:
  /// `AppDatabase(NativeDatabase.memory())`.
  AppDatabase([QueryExecutor? executor])
      : super(executor ??
            driftDatabase(
              name: 'devocionales',
              // En el navegador: SQLite en WebAssembly. Estos dos archivos
              // deben estar en la carpeta web/ del proyecto.
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ));

  // -------------------------------------------------------------------
  // MIGRACIONES
  // -------------------------------------------------------------------

  /// Versión de la ESTRUCTURA de tablas (no del contenido bíblico).
  ///
  /// Cuando cambies el esquema en una versión futura de la app:
  ///   1. Modifica el archivo .drift.
  ///   2. Sube este número en 1.
  ///   3. Agrega el paso correspondiente en [_upgradeFrom].
  ///   4. Ejecuta `dart run drift_dev make-migrations` para guardar una
  ///      foto del esquema y generar pruebas de migración.
  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        // Instalación nueva: crea todas las tablas, índices y triggers.
        onCreate: (m) => m.createAll(),

        // Actualización de la app: aplica los pasos uno por uno.
        // Un usuario que salte de la v1 a la v6 pasará por cada paso: 1→2, 2→3...
        // Las claves foráneas aún están desactivadas aquí (se activan en
        // beforeOpen), lo que permite reconstruir tablas sin errores.
        onUpgrade: (m, from, to) async {
          for (var version = from; version < to; version++) {
            await _upgradeFrom(m, version);
          }
        },

        // Se ejecuta en cada apertura, después de las migraciones.
        beforeOpen: (details) async {
          // SQLite trae las claves foráneas APAGADAS por defecto.
          // Sin esto, ON DELETE CASCADE y REFERENCES no harían nada.
          await customStatement('PRAGMA foreign_keys = ON');

          // En desarrollo, verifica que una migración no dejó datos rotos.
          if (kDebugMode && details.hadUpgrade) {
            final broken = await customSelect('PRAGMA foreign_key_check').get();
            assert(broken.isEmpty, 'Migración con claves foráneas rotas: '
                '${broken.map((r) => r.data).toList()}');
          }
        },
      );

  /// Un paso de migración: de [version] a [version] + 1.
  Future<void> _upgradeFrom(Migrator m, int version) async {
    switch (version) {
      case 1: // v1 -> v2: comentario bíblico (tablas de contenido fijo)
        await m.createTable(commentaryBookIntros);
        await m.createTable(commentaryChapters);
        await m.createTable(commentarySections);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_commentary_location '
          'ON commentary_sections (book_id, chapter, verse_start)',
        );
      case 2: // v2 -> v3: registro de ayunos
        await m.createTable(fasts);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_fasts_start ON fasts (start_date)',
        );
      case 3: // v3 -> v4: ayunos interrumpidos y compromisos
        await m.addColumn(fasts, fasts.cancelledAt);
        await m.createTable(commitments);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_commitments_start '
          'ON commitments (starts_at)',
        );
      case 4: // v4 -> v5: "Lo que aprendí hoy"
        await m.createTable(learnings);
      case 5: // v5 -> v6: libros propios (.md) con racha por libro
        await m.createTable(readingBooks);
        await m.createTable(readingChapters);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_reading_chapters_read '
          'ON reading_chapters (book_id, read_at)',
        );
      case 6: // v6 -> v7: autor en las notas personales
        await m.addColumn(notes, notes.author);
      // Ejemplo de cómo se verá en el futuro:
      //
      // case 1: // v1 -> v2: notas fijadas arriba
      //   await m.addColumn(notes, notes.isPinned);
      //
      // case 2: // v2 -> v3: nueva tabla de planes de lectura
      //   await m.createTable(readingPlans);
      default:
        throw StateError('Falta el paso de migración desde la versión $version');
    }
  }

  // -------------------------------------------------------------------
  // SEPARACIÓN CONTENIDO / USUARIO
  // -------------------------------------------------------------------

  /// Tablas con datos del usuario, en orden seguro para restaurar
  /// (padres antes que hijos). El servicio de respaldo (etapa 8) exporta
  /// solo estas; la Biblia y el diccionario nunca salen del teléfono.
  List<TableInfo<Table, Object?>> get userTables => [
        sections,
        notes,
        noteReferences,
        highlights,
        favorites,
        prayerRequests,
        prayerReferences,
        fasts,
        commitments,
        learnings,
        readingBooks,
        readingChapters,
      ];

  // -------------------------------------------------------------------
  // METADATOS
  // -------------------------------------------------------------------

  Future<String?> getMeta(String key) async {
    final row = await (select(appMeta)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setMeta(String key, String value) => into(appMeta)
      .insertOnConflictUpdate(AppMetaCompanion.insert(key: key, value: value));
}
