import 'package:drift/drift.dart';

import '../data/database/app_database.dart';
import '../utils/formatters.dart';

/// Compromisos del calendario.
class CommitmentRepository {
  CommitmentRepository(this._db);

  final AppDatabase _db;

  /// Compromisos entre dos fechas (calendario). Usa idx_commitments_start.
  Stream<List<Commitment>> watchBetween(DateTime start, DateTime end) {
    return (_db.select(_db.commitments)
          ..where((c) =>
              c.startsAt.isBiggerOrEqualValue(start) &
              c.startsAt.isSmallerThanValue(end))
          ..orderBy([(c) => OrderingTerm.asc(c.startsAt)]))
        .watch();
  }

  /// Próximos compromisos pendientes, desde hoy (Inicio).
  Stream<List<Commitment>> watchUpcoming({int limit = 3}) {
    return (_db.select(_db.commitments)
          ..where((c) =>
              c.isDone.equals(false) &
              c.startsAt.isBiggerOrEqualValue(dateOnly(DateTime.now())))
          ..orderBy([(c) => OrderingTerm.asc(c.startsAt)])
          ..limit(limit))
        .watch();
  }

  /// Pendientes con recordatorio (para volver a programarlos al abrir).
  Future<List<Commitment>> withPendingReminders() {
    return (_db.select(_db.commitments)
          ..where((c) =>
              c.isDone.equals(false) &
              c.reminderMinutes.isNotNull() &
              c.startsAt.isBiggerOrEqualValue(
                  DateTime.now().subtract(const Duration(days: 1)))))
        .get();
  }

  Future<Commitment?> get(int id) =>
      (_db.select(_db.commitments)..where((c) => c.id.equals(id)))
          .getSingleOrNull();

  /// Crea o actualiza; devuelve el compromiso guardado.
  Future<Commitment> save({
    int? id,
    required String title,
    required String notes,
    required DateTime startsAt,
    required bool hasTime,
    int? reminderMinutes,
  }) async {
    final now = DateTime.now();
    final int savedId;
    if (id == null) {
      savedId = await _db.into(_db.commitments).insert(CommitmentsCompanion.insert(
            title: title.trim(),
            notes: Value(notes.trim()),
            startsAt: startsAt,
            hasTime: Value(hasTime),
            reminderMinutes: Value(reminderMinutes),
            createdAt: now,
            updatedAt: now,
          ));
    } else {
      savedId = id;
      await (_db.update(_db.commitments)..where((c) => c.id.equals(id)))
          .write(CommitmentsCompanion(
        title: Value(title.trim()),
        notes: Value(notes.trim()),
        startsAt: Value(startsAt),
        hasTime: Value(hasTime),
        reminderMinutes: Value(reminderMinutes),
        updatedAt: Value(now),
      ));
    }
    return (await get(savedId))!;
  }

  Future<void> setDone(int id, bool done) =>
      (_db.update(_db.commitments)..where((c) => c.id.equals(id))).write(
          CommitmentsCompanion(
              isDone: Value(done), updatedAt: Value(DateTime.now())));

  Future<void> delete(int id) =>
      (_db.delete(_db.commitments)..where((c) => c.id.equals(id))).go();
}
