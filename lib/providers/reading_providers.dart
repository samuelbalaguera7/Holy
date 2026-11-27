import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../repositories/reading_repository.dart';
import '../utils/streak.dart';
import 'repository_providers.dart';

/// Avance y racha de un libro.
class BookStats {
  const BookStats({required this.readCount, required this.streak});
  static const empty = BookStats(readCount: 0, streak: Streak.none);
  final int readCount;
  final Streak streak;
}

final readingBooksProvider = StreamProvider.autoDispose<List<ReadingBook>>(
  (ref) => ref.watch(readingRepositoryProvider).watchBooks(),
);

final readingBookProvider =
    StreamProvider.autoDispose.family<ReadingBook?, int>((ref, id) {
  return ref.watch(readingRepositoryProvider).watchBook(id);
});

/// Avance y racha de TODOS los libros, en una sola consulta.
final bookStatsProvider =
    StreamProvider.autoDispose<Map<int, BookStats>>((ref) {
  return ref.watch(readingRepositoryProvider).watchReadDates().map((rows) {
    final byBook = <int, List<DateTime>>{};
    for (final (bookId, readAt) in rows) {
      (byBook[bookId] ??= []).add(readAt);
    }
    return {
      for (final e in byBook.entries)
        e.key: BookStats(
          readCount: e.value.length,
          streak: Streak.fromDates(e.value),
        ),
    };
  });
});

final chapterIndexProvider =
    StreamProvider.autoDispose.family<List<ChapterSummary>, int>((ref, bookId) {
  return ref.watch(readingRepositoryProvider).watchChapterIndex(bookId);
});

final readingChapterProvider =
    StreamProvider.autoDispose.family<ReadingChapter?, int>((ref, id) {
  return ref.watch(readingRepositoryProvider).watchChapter(id);
});

final bookLearningsProvider =
    StreamProvider.autoDispose.family<List<ChapterLearning>, int>((ref, bookId) {
  return ref.watch(readingRepositoryProvider).watchLearnings(bookId);
});
