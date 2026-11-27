import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../repositories/bible_repository.dart';
import '../repositories/commentary_repository.dart';
import '../repositories/commitment_repository.dart';
import '../repositories/learning_repository.dart';
import '../repositories/fast_repository.dart';
import '../repositories/notes_repository.dart';
import '../repositories/prayer_repository.dart';
import '../repositories/reading_repository.dart';
import '../repositories/verse_marks_repository.dart';
import 'database_providers.dart';

final notesRepositoryProvider = Provider<NotesRepository>(
  (ref) => NotesRepository(ref.watch(databaseProvider)),
);

final bibleRepositoryProvider = Provider<BibleRepository>(
  (ref) => BibleRepository(ref.watch(databaseProvider)),
);

/// Los 66 libros indexados por id. Se cargan una sola vez y se reutilizan
/// para mostrar nombres en las referencias ("Juan 3:16").
final booksProvider = FutureProvider<Map<int, Book>>((ref) async {
  await ref.watch(contentImportProvider.future);
  final books = await ref.watch(bibleRepositoryProvider).getBooks();
  return {for (final b in books) b.id: b};
});

final verseMarksRepositoryProvider = Provider<VerseMarksRepository>(
  (ref) => VerseMarksRepository(ref.watch(databaseProvider)),
);

final prayerRepositoryProvider = Provider<PrayerRepository>(
  (ref) => PrayerRepository(ref.watch(databaseProvider)),
);

final commentaryRepositoryProvider = Provider<CommentaryRepository>(
  (ref) => CommentaryRepository(ref.watch(databaseProvider)),
);

final fastRepositoryProvider = Provider<FastRepository>(
  (ref) => FastRepository(ref.watch(databaseProvider)),
);

final commitmentRepositoryProvider = Provider<CommitmentRepository>(
  (ref) => CommitmentRepository(ref.watch(databaseProvider)),
);

final learningRepositoryProvider = Provider<LearningRepository>(
  (ref) => LearningRepository(ref.watch(databaseProvider)),
);

final readingRepositoryProvider = Provider<ReadingRepository>(
  (ref) => ReadingRepository(ref.watch(databaseProvider)),
);
