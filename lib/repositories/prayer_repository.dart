import 'package:drift/drift.dart';

import '../data/database/app_database.dart';
import '../models/bible_reference.dart';
import '../models/enums.dart';
import '../models/prayer_detail.dart';

/// Registro de oración: peticiones, su estado y sus referencias.
class PrayerRepository {
  PrayerRepository(this._db);

  final AppDatabase _db;

  /// Peticiones de un estado. Pendientes: las más recientes primero.
  /// Respondidas: las respondidas más recientemente primero.
  Stream<List<PrayerRequest>> watchPrayers(PrayerStatus status) {
    final query = _db.select(_db.prayerRequests)
      // ENUMNAME guarda el nombre del enum como texto ('pending').
      ..where((p) => p.status.equals(status.name))
      ..orderBy([
        (p) => status == PrayerStatus.answered
            ? OrderingTerm.desc(p.answeredAt)
            : OrderingTerm.desc(p.createdAt),
        (p) => OrderingTerm.desc(p.id),
      ]);
    return query.watch();
  }

  Future<PrayerDetail?> getPrayer(int id) async {
    final request = await (_db.select(_db.prayerRequests)
          ..where((p) => p.id.equals(id)))
        .getSingleOrNull();
    if (request == null) return null;

    final refs = await (_db.select(_db.prayerReferences)
          ..where((r) => r.prayerId.equals(id))
          ..orderBy([(r) => OrderingTerm.asc(r.id)]))
        .get();

    return PrayerDetail(
      request: request,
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

  /// Crea ([id] null, queda "pendiente") o actualiza el texto de una
  /// petición con sus referencias, en una sola transacción.
  Future<int> savePrayer({
    int? id,
    required String title,
    required String description,
    required List<BibleReference> references,
    DateTime? createdAt,
  }) {
    return _db.transaction(() async {
      final now = DateTime.now();
      final int prayerId;

      if (id == null) {
        prayerId = await _db.into(_db.prayerRequests).insert(
              PrayerRequestsCompanion.insert(
                title: title,
                descriptionMarkdown: Value(description),
                status: PrayerStatus.pending,
                createdAt: createdAt ?? now,
                updatedAt: now,
              ),
            );
      } else {
        prayerId = id;
        await (_db.update(_db.prayerRequests)
              ..where((p) => p.id.equals(prayerId)))
            .write(PrayerRequestsCompanion(
          title: Value(title),
          descriptionMarkdown: Value(description),
          createdAt: createdAt == null
              ? const Value.absent()
              : Value(createdAt),
          updatedAt: Value(now),
        ));
        await (_db.delete(_db.prayerReferences)
              ..where((r) => r.prayerId.equals(prayerId)))
            .go();
      }

      await _db.batch((batch) {
        batch.insertAll(_db.prayerReferences, [
          for (final r in references)
            PrayerReferencesCompanion.insert(
              prayerId: prayerId,
              bookId: r.bookId,
              chapter: Value(r.chapter),
              verseStart: Value(r.verseStart),
              verseEnd: Value(r.verseEnd),
            ),
        ]);
      });
      return prayerId;
    });
  }

  /// Marca como respondida (o corrige la fecha y el testimonio).
  Future<void> markAnswered(
    int id, {
    required DateTime answeredAt,
    required String note,
  }) {
    return (_db.update(_db.prayerRequests)..where((p) => p.id.equals(id)))
        .write(PrayerRequestsCompanion(
      status: const Value(PrayerStatus.answered),
      answeredAt: Value(answeredAt),
      answerNote: Value(note.trim().isEmpty ? null : note.trim()),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Vuelve a pendiente. El testimonio NO se borra: si se marcó por
  /// error, al volver a marcarla respondida el texto sigue ahí.
  Future<void> markPending(int id) {
    return (_db.update(_db.prayerRequests)..where((p) => p.id.equals(id)))
        .write(PrayerRequestsCompanion(
      status: const Value(PrayerStatus.pending),
      answeredAt: const Value(null),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Borra la petición; sus referencias se borran en cascada.
  Future<void> deletePrayer(int id) {
    return (_db.delete(_db.prayerRequests)..where((p) => p.id.equals(id)))
        .go();
  }
}
