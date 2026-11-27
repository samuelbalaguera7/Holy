import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../models/verse_id.dart';
import 'bible_providers.dart';
import 'repository_providers.dart';

/// Comentario del versículo (el parámetro es el id LLCCCVVV).
final verseCommentaryProvider = FutureProvider.autoDispose
    .family<List<CommentarySection>, int>((ref, verseId) {
  return ref.watch(commentaryRepositoryProvider).sectionsForVerse(
        VerseId.bookOf(verseId),
        VerseId.chapterOf(verseId),
        VerseId.verseOf(verseId),
      );
});

/// Comentario completo de un capítulo: resumen + secciones.
typedef ChapterCommentary = ({String? outline, List<CommentarySection> sections});

final chapterCommentaryProvider = FutureProvider.autoDispose
    .family<ChapterCommentary, ChapterKey>((ref, key) async {
  final repo = ref.watch(commentaryRepositoryProvider);
  return (
    outline: await repo.chapterOutline(key.bookId, key.chapter),
    sections: await repo.chapterSections(key.bookId, key.chapter),
  );
});

/// Introducción de un libro.
final bookIntroProvider = FutureProvider.autoDispose.family<String?, int>(
  (ref, bookId) => ref.watch(commentaryRepositoryProvider).bookIntro(bookId),
);

/// "Versículos 14–18" / "Versículo 5"
String commentaryRangeLabel(CommentarySection s) => s.verseStart == s.verseEnd
    ? 'Versículo ${s.verseStart}'
    : 'Versículos ${s.verseStart}–${s.verseEnd}';

/// Versículos donde empieza un pasaje comentado (indicador del lector).
final commentaryStartsProvider = FutureProvider.autoDispose
    .family<Map<int, int>, ChapterKey>((ref, key) {
  return ref
      .watch(commentaryRepositoryProvider)
      .sectionStarts(key.bookId, key.chapter);
});
