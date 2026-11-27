import 'package:drift/drift.dart';

import '../data/database/app_database.dart';
import '../utils/formatters.dart';

/// Registro de ayunos.
class FastRepository {
  FastRepository(this._db);

  final AppDatabase _db;

  /// Todos los ayunos, los más recientes primero.
  /// RENDIMIENTO: son pocos registros; el calendario y la lista comparten
  /// esta misma consulta y calculan los días en memoria.
  Stream<List<Fast>> watchFasts() {
    return (_db.select(_db.fasts)
          ..orderBy([
            (f) => OrderingTerm.desc(f.startDate),
            (f) => OrderingTerm.desc(f.id),
          ]))
        .watch();
  }

  Stream<Fast?> watchFast(int id) {
    return (_db.select(_db.fasts)..where((f) => f.id.equals(id)))
        .watchSingleOrNull();
  }

  /// Ayuno con duración: el día final se calcula y queda marcado.
  Future<int> createPlanned({
    required String purpose,
    required DateTime start,
    required int days,
  }) {
    final first = dateOnly(start);
    final last = DateTime(first.year, first.month, first.day + days - 1);
    return _insert(purpose, first, plannedDays: days, end: last);
  }

  /// Ayuno abierto: se termina después con [finish].
  Future<int> createOpen({required String purpose, required DateTime start}) =>
      _insert(purpose, dateOnly(start));

  Future<int> _insert(String purpose, DateTime start,
      {int? plannedDays, DateTime? end}) {
    final now = DateTime.now();
    return _db.into(_db.fasts).insert(FastsCompanion.insert(
          purpose: purpose.trim(),
          startDate: start,
          plannedDays: Value(plannedDays),
          endDate: Value(end),
          createdAt: now,
          updatedAt: now,
        ));
  }

  Future<void> finish(int id, DateTime end) => _update(
      id, FastsCompanion(endDate: Value(dateOnly(end))));

  /// Interrumpe un ayuno. Si aún no había empezado, se elimina; si ya
  /// empezó, queda registrado hasta hoy y marcado como interrumpido.
  /// Devuelve true si se eliminó.
  Future<bool> cancel(Fast fast) async {
    final today = dateOnly(DateTime.now());
    if (dateOnly(fast.startDate).isAfter(today)) {
      await delete(fast.id);
      return true;
    }
    final end = fast.endDate;
    await _update(
      fast.id,
      FastsCompanion(
        cancelledAt: Value(today),
        endDate: Value(end == null || dateOnly(end).isAfter(today) ? today : end),
      ),
    );
    return false;
  }

  Future<void> updatePurpose(int id, String purpose) =>
      _update(id, FastsCompanion(purpose: Value(purpose.trim())));

  Future<void> updateNotes(int id, String notes) =>
      _update(id, FastsCompanion(notesMarkdown: Value(notes)));

  Future<void> _update(int id, FastsCompanion changes) {
    return (_db.update(_db.fasts)..where((f) => f.id.equals(id)))
        .write(changes.copyWith(updatedAt: Value(DateTime.now())));
  }

  Future<void> delete(int id) =>
      (_db.delete(_db.fasts)..where((f) => f.id.equals(id))).go();
}
