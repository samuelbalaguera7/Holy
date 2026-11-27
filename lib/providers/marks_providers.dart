import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/enums.dart';
import '../models/marked_passage.dart';
import 'bible_providers.dart';
import 'repository_providers.dart';

/// Colores resaltados en un capítulo, para pintar el lector.
final chapterHighlightsProvider = StreamProvider.autoDispose
    .family<Map<int, HighlightColor>, ChapterKey>((ref, key) {
  return ref
      .watch(verseMarksRepositoryProvider)
      .watchChapterHighlights(key.bookId, key.chapter);
});

/// Color actual de un versículo (null = sin resaltar).
final verseHighlightProvider =
    StreamProvider.autoDispose.family<HighlightColor?, int>((ref, verseId) {
  return ref.watch(verseMarksRepositoryProvider).watchHighlight(verseId);
});

/// ¿Es favorito este versículo?
final verseFavoriteProvider =
    StreamProvider.autoDispose.family<bool, int>((ref, verseId) {
  return ref.watch(verseMarksRepositoryProvider).watchIsFavorite(verseId);
});

/// Lista de resaltados; el parámetro es el filtro de color (null = todos).
final highlightsListProvider = StreamProvider.autoDispose
    .family<List<MarkedPassage>, HighlightColor?>((ref, color) {
  return ref
      .watch(verseMarksRepositoryProvider)
      .watchHighlights(color: color)
      .map(groupMarkedVerses);
});

final favoritesListProvider =
    StreamProvider.autoDispose<List<MarkedPassage>>((ref) {
  return ref
      .watch(verseMarksRepositoryProvider)
      .watchFavorites()
      .map(groupMarkedVerses);
});
