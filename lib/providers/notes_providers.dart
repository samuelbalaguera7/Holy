import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/database/app_database.dart';
import '../models/note_card_data.dart';
import '../models/note_sort.dart';
import '../models/section_summary.dart';
import 'repository_providers.dart';
import 'settings_providers.dart';

/// Pestaña "Libros". Se actualiza sola al crear o borrar notas.
final bookSectionsProvider = StreamProvider.autoDispose<List<SectionSummary>>(
  (ref) => ref.watch(notesRepositoryProvider).watchBookSections(),
);

/// Pestaña "Mis secciones".
final customSectionsProvider =
    StreamProvider.autoDispose<List<SectionSummary>>(
  (ref) => ref.watch(notesRepositoryProvider).watchCustomSections(),
);

/// Orden elegido para las listas de notas (se recuerda al cerrar la app).
class NoteSortNotifier extends Notifier<NoteSort> {
  @override
  NoteSort build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(PrefKeys.noteSort);
    return NoteSort.values.asNameMap()[saved] ?? NoteSort.newest;
  }

  void select(NoteSort sort) {
    state = sort;
    ref.read(sharedPreferencesProvider).setString(PrefKeys.noteSort, sort.name);
  }
}

final noteSortProvider =
    NotifierProvider<NoteSortNotifier, NoteSort>(NoteSortNotifier.new);

/// Notas de una sección (el parámetro es el id de la sección).
final sectionNotesProvider =
    StreamProvider.autoDispose.family<List<Note>, int>((ref, sectionId) {
  final sort = ref.watch(noteSortProvider);
  return ref.watch(notesRepositoryProvider).watchNotes(sectionId, sort);
});

/// Tarjetas de notas de una sección (con referencias).
final sectionNoteCardsProvider =
    StreamProvider.autoDispose.family<List<NoteCardData>, int>((ref, sectionId) {
  final sort = ref.watch(noteSortProvider);
  return ref.watch(notesRepositoryProvider).watchNoteCards(sectionId, sort);
});

/// Resultados de la búsqueda global de notas.
final noteSearchProvider =
    FutureProvider.autoDispose.family<List<Note>, String>(
  (ref, query) => ref.watch(notesRepositoryProvider).searchNotes(query),
);

/// Última nota editada (Inicio).
final latestNoteProvider = StreamProvider.autoDispose<Note?>(
  (ref) => ref.watch(notesRepositoryProvider).watchLatestNote(),
);

/// Notas de un mes, para el calendario (el parámetro es el día 1 del mes).
final monthNotesProvider =
    StreamProvider.autoDispose.family<List<Note>, DateTime>((ref, month) {
  return ref.watch(notesRepositoryProvider).watchNotesBetween(
        DateTime(month.year, month.month),
        DateTime(month.year, month.month + 1),
      );
});
