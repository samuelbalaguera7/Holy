import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../models/verse_id.dart';
import 'repository_providers.dart';
import 'settings_providers.dart';

/// Identifica un capítulo: (libro, capítulo).
typedef ChapterKey = ({int bookId, int chapter});

/// Versículos de un capítulo. autoDispose libera la memoria cuando el
/// capítulo deja de verse: nunca hay más de uno o dos capítulos cargados.
final chapterVersesProvider =
    FutureProvider.autoDispose.family<List<Verse>, ChapterKey>((ref, key) {
  return ref.watch(bibleRepositoryProvider).getChapter(key.bookId, key.chapter);
});

/// Números de versículo con notas en un capítulo. Es un Stream: al guardar
/// una nota desde el panel, el indicador aparece sin recargar.
final annotatedVersesProvider =
    StreamProvider.autoDispose.family<Set<int>, ChapterKey>((ref, key) {
  return ref
      .watch(notesRepositoryProvider)
      .watchAnnotatedVerses(key.bookId, key.chapter);
});

/// Notas de un versículo (el parámetro es el id LLCCCVVV).
final verseNotesProvider =
    StreamProvider.autoDispose.family<List<Note>, int>((ref, verseId) {
  return ref.watch(notesRepositoryProvider).watchNotesForVerse(
        VerseId.bookOf(verseId),
        VerseId.chapterOf(verseId),
        VerseId.verseOf(verseId),
      );
});

/// Palabras del diccionario de un versículo.
final verseDictionaryProvider =
    FutureProvider.autoDispose.family<List<DictionaryEntry>, int>(
  (ref, verseId) =>
      ref.watch(bibleRepositoryProvider).dictionaryForVerse(verseId),
);

/// Último capítulo leído, para "Continuar leyendo" (se recuerda al
/// cerrar la app).
class LastReadingNotifier extends Notifier<ChapterKey?> {
  @override
  ChapterKey? build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final book = prefs.getInt(PrefKeys.lastBook);
    final chapter = prefs.getInt(PrefKeys.lastChapter);
    if (book == null || chapter == null) return null;
    return (bookId: book, chapter: chapter);
  }

  void setPosition(int bookId, int chapter) {
    state = (bookId: bookId, chapter: chapter);
    ref.read(sharedPreferencesProvider)
      ..setInt(PrefKeys.lastBook, bookId)
      ..setInt(PrefKeys.lastChapter, chapter);
  }
}

final lastReadingProvider =
    NotifierProvider<LastReadingNotifier, ChapterKey?>(LastReadingNotifier.new);

/// Resultados del buscador del diccionario (el parámetro es el texto).
final dictionarySearchProvider =
    FutureProvider.autoDispose.family<List<DictionaryEntry>, String>(
  (ref, query) => ref.watch(bibleRepositoryProvider).searchDictionary(query),
);

/// Versículos donde aparece una palabra del diccionario.
final dictionaryVersesProvider = FutureProvider.autoDispose
    .family<List<({Verse verse, String bookName})>, int>(
  (ref, entryId) => ref.watch(bibleRepositoryProvider).versesForEntry(entryId),
);

/// Títulos de los Salmos ("Salmo de David."), por número de salmo.
/// Archivo de unos 8 KB que se lee una sola vez y queda en memoria.
final psalmTitlesProvider = FutureProvider<Map<int, String>>((ref) async {
  try {
    final raw = await rootBundle.loadString('assets/data/psalm_titles.json');
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return {for (final e in map.entries) int.parse(e.key): e.value as String};
  } catch (_) {
    return const {};
  }
});
