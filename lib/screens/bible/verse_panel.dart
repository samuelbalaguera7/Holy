import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../models/bible_reference.dart';
import '../../providers/bible_providers.dart';
import '../../providers/commentary_providers.dart';
import '../../providers/repository_providers.dart';
import '../../utils/formatters.dart';
import '../../widgets/bible/dictionary_entry_sheet.dart';
import '../../widgets/bible/verse_marks_controls.dart';
import '../../widgets/share/share_card.dart';
import '../commentary/commentary_screens.dart';
import '../share/share_screen.dart';
import '../notes/note_screen.dart';

/// Abre el panel de un versículo: texto, notas, nueva nota y diccionario.
/// Se puede arrastrar hacia arriba para verlo completo.
Future<void> showVersePanel(
  BuildContext context, {
  required Verse verse,
  required String bookName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 320),
      reverseDuration: Duration(milliseconds: 200),
    ),
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.55,
      minChildSize: 0.3,
      maxChildSize: 0.92,
      builder: (context, scrollController) => _VersePanel(
        verse: verse,
        bookName: bookName,
        scrollController: scrollController,
      ),
    ),
  );
}

class _VersePanel extends ConsumerWidget {
  const _VersePanel({
    required this.verse,
    required this.bookName,
    required this.scrollController,
  });

  final Verse verse;
  final String bookName;
  final ScrollController scrollController;

  String get _reference => '$bookName ${verse.chapter}:${verse.verse}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final notes = ref.watch(verseNotesProvider(verse.id));
    final words = ref.watch(verseDictionaryProvider(verse.id));
    final commentary = ref.watch(verseCommentaryProvider(verse.id));

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        Text(
          _reference,
          style: theme.textTheme.titleMedium
              ?.copyWith(color: theme.colorScheme.primary),
        ),
        const SizedBox(height: 8),
        Text(verse.content,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.5)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: () => _newNote(context, ref),
              icon: const Icon(Icons.note_add_outlined),
              label: const Text('Nueva nota'),
            ),
            OutlinedButton.icon(
              onPressed: () => _copy(context),
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copiar'),
            ),
            OutlinedButton.icon(
              onPressed: () {
                openShareScreen(context,
                    ShareContent(reference: _reference, verseText: verse.content));
              },
              icon: const Icon(Icons.ios_share, size: 18),
              label: const Text('Compartir'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        VerseMarksControls(verseId: verse.id),

        const SizedBox(height: 24),
        const _SectionTitle('Notas'),
        notes.when(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => Text('Error: $e'),
          data: (list) => list.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text('Aún no hay notas en este versículo.',
                      style: TextStyle(color: muted)),
                )
              : Column(
                  children: [
                    for (final note in list)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.description_outlined),
                        title: Text(
                          note.title.isEmpty ? 'Sin título' : note.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(formatDate(note.createdAt)),
                        onTap: () => _openNote(context, note),
                      ),
                  ],
                ),
        ),

        // Comentario de Matthew Henry del pasaje que incluye este versículo.
        ...switch (commentary) {
          AsyncData(:final value) when value.isNotEmpty => [
              const SizedBox(height: 24),
              const _SectionTitle('Comentario'),
              for (final section in value)
                _CommentaryPreview(
                  section: section,
                  onOpen: () => _openCommentary(context, ref, section),
                ),
            ],
          _ => const <Widget>[],
        },

        // El diccionario solo aparece si hay palabras para este versículo.
        ...switch (words) {
          AsyncData(:final value) when value.isNotEmpty => [
              const SizedBox(height: 24),
              const _SectionTitle('Diccionario'),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final entry in value)
                    ActionChip(
                      avatar: const Icon(Icons.translate, size: 18),
                      label: Text(
                        entry.strongNumber == null
                            ? entry.spanishWord
                            : '${entry.spanishWord} · ${entry.strongNumber}',
                      ),
                      onPressed: () => showDictionaryEntrySheet(context, entry),
                    ),
                ],
              ),
            ],
          _ => const <Widget>[],
        },
      ],
    );
  }

  /// Crea una nota en la sección del libro, ya vinculada a este versículo.
  /// El panel queda abierto debajo: al volver, la nota aparece en la lista.
  Future<void> _newNote(BuildContext context, WidgetRef ref) async {
    final sectionId =
        await ref.read(notesRepositoryProvider).getBookSectionId(verse.bookId);
    if (!context.mounted) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => NoteScreen(
        sectionId: sectionId,
        initialReference: BibleReference(
          bookId: verse.bookId,
          chapter: verse.chapter,
          verseStart: verse.verse,
        ),
      ),
    ));
  }

  void _openCommentary(
      BuildContext context, WidgetRef ref, CommentarySection section) {
    final book = switch (ref.read(booksProvider)) {
      AsyncData(:final value) => value[verse.bookId],
      _ => null,
    };
    if (book == null) return;
    openCommentaryChapter(context, book, verse.chapter, sectionId: section.id);
  }

  void _openNote(BuildContext context, Note note) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => NoteScreen(sectionId: note.sectionId, noteId: note.id),
    ));
  }

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(text: '${verse.content}\n— $_reference (RV1909)'),
    );
    if (context.mounted) Navigator.pop(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Versículo copiado')),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(text, style: theme.textTheme.titleSmall),
    );
  }
}

/// Extracto del comentario en el panel, con acceso al texto completo.
class _CommentaryPreview extends StatelessWidget {
  const _CommentaryPreview({required this.section, required this.onOpen});

  final CommentarySection section;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Matthew Henry · ${commentaryRangeLabel(section)}',
          style: theme.textTheme.labelMedium
              ?.copyWith(color: theme.colorScheme.primary),
        ),
        const SizedBox(height: 4),
        Text(
          section.content.replaceAll('\n\n', ' '),
          maxLines: 5,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(onPressed: onOpen, child: const Text('Leer completo')),
        ),
      ],
    );
  }
}
