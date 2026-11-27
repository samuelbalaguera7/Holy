import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../models/note_card_data.dart';
import '../../models/note_sort.dart';
import '../../models/section_summary.dart';
import '../../providers/notes_providers.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/notes/note_tile.dart';
import 'note_screen.dart';

/// Notas de una sección (un libro o una sección personalizada).
class SectionNotesScreen extends ConsumerWidget {
  const SectionNotesScreen({super.key, required this.section});

  final SectionSummary section;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(sectionNoteCardsProvider(section.id));
    final books = switch (ref.watch(booksProvider)) {
      AsyncData(:final value) => value,
      _ => const <int, Book>{},
    };
    String label(NoteCardData d) => d.references
        .map((r) => r.format(books[r.bookId]?.name ?? ''))
        .join('; ');
    final sort = ref.watch(noteSortProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(section.name),
        actions: [
          PopupMenuButton<NoteSort>(
            icon: const Icon(Icons.sort),
            tooltip: 'Ordenar',
            onSelected: ref.read(noteSortProvider.notifier).select,
            itemBuilder: (_) => [
              for (final option in NoteSort.values)
                CheckedPopupMenuItem(
                  value: option,
                  checked: option == sort,
                  child: Text(option.label),
                ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openNote(context),
        icon: const Icon(Icons.add),
        label: const Text('Nueva nota'),
      ),
      body: notes.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(section.isBookSection
                ? 'Aún no tienes notas en ${section.name}.'
                : 'Esta sección aún no tiene notas.',
                icon: Icons.edit_note);
          }
          // ListView.builder construye solo las tarjetas visibles.
          return ListView.builder(
            padding: const EdgeInsets.only(top: 6, bottom: 88),
            itemCount: list.length,
            itemBuilder: (context, i) => NoteCard(
              data: list[i],
              referenceLabel: label(list[i]),
              fallbackBookId: section.bookId,
              showUpdatedDate: sort == NoteSort.recentlyEdited,
              onTap: () => _openNote(context, noteId: list[i].note.id),
            ),
          );
        },
      ),
    );
  }

  void _openNote(BuildContext context, {int? noteId}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NoteScreen(sectionId: section.id, noteId: noteId),
      ),
    );
  }
}
