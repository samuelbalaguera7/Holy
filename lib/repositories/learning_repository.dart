import 'package:drift/drift.dart';

import '../data/database/app_database.dart';
import '../utils/formatters.dart';

/// "Lo que aprendí hoy": una reflexión por día.
///
/// RENDIMIENTO: la columna day es UNIQUE (tiene índice propio), así que
/// buscar un día o un mes no recorre la tabla.
class LearningRepository {
  LearningRepository(this._db);

  final AppDatabase _db;

  /// Se busca por rango [día, día siguiente) para no depender del formato
  /// exacto con que se guardó la hora.
  Expression<bool> _onDay(Learnings t, DateTime day) {
    final start = dateOnly(day);
    final end = DateTime(start.year, start.month, start.day + 1);
    return t.day.isBiggerOrEqualValue(start) & t.day.isSmallerThanValue(end);
  }

  Stream<Learning?> watchDay(DateTime day) =>
      (_db.select(_db.learnings)
            ..where((t) => _onDay(t, day))
            ..limit(1))
          .watchSingleOrNull();

  Future<Learning?> getDay(DateTime day) =>
      (_db.select(_db.learnings)
            ..where((t) => _onDay(t, day))
            ..limit(1))
          .getSingleOrNull();

  /// Aprendizajes de un mes (para marcar los días en el calendario).
  Stream<List<Learning>> watchBetween(DateTime start, DateTime end) =>
      (_db.select(_db.learnings)
            ..where((t) =>
                t.day.isBiggerOrEqualValue(start) &
                t.day.isSmallerThanValue(end))
            ..orderBy([(t) => OrderingTerm.asc(t.day)]))
          .watch();

  /// Guarda lo aprendido ese día. Un texto vacío lo borra.
  Future<void> save(DateTime day, String content) async {
    final text = content.trimRight();
    final existing = await (_db.select(_db.learnings)
          ..where((t) => _onDay(t, day))
          ..limit(1))
        .getSingleOrNull();
    final now = DateTime.now();
    if (text.trim().isEmpty) {
      if (existing != null) {
        await (_db.delete(_db.learnings)
              ..where((t) => t.id.equals(existing.id)))
            .go();
      }
      return;
    }
    if (existing == null) {
      await _db.into(_db.learnings).insert(LearningsCompanion.insert(
            day: dateOnly(day),
            content: text,
            createdAt: now,
            updatedAt: now,
          ));
    } else if (existing.content != text) {
      await (_db.update(_db.learnings)..where((t) => t.id.equals(existing.id)))
          .write(LearningsCompanion(
        content: Value(text),
        updatedAt: Value(now),
      ));
    }
  }
}
